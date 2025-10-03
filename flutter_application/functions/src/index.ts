import {VertexAI} from "@google-cloud/vertexai";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";
import { onSchedule } from "firebase-functions/v2/scheduler";

admin.initializeApp();
const db = admin.firestore();

interface RequestData {
  referralCode: string;
}

// MUDANÇA PRINCIPAL: Usamos "onCall" da v2 e a assinatura da função agora é "(request) => ..."
export const processReferral = onCall<RequestData>(async (request) => {
  // MUDANÇA: Verificamos a autenticação em request.auth
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "Você precisa estar logado para processar uma indicação.",
    );
  }

  // MUDANÇA: Pegamos o código de indicação de request.data.referralCode
  const referralCode = request.data.referralCode;
  // MUDANÇA: Pegamos o UID de request.auth.uid
  const newUserUid = request.auth.uid;

  if (!referralCode) {
    logger.info("Nenhum código de indicação fornecido.");
    return { success: true, message: "Cadastro sem indicação." };
  }

  const referrerQuery = await db.collection("users")
    .where("referralCode", "==", referralCode).limit(1).get();

  if (referrerQuery.empty) {
    throw new HttpsError("not-found", "Código de indicação inválido.");
  }
  
  const referrerDoc = referrerQuery.docs[0];
  const referrerUid = referrerDoc.id;

  if (referrerUid === newUserUid) {
    throw new HttpsError(
      "invalid-argument", "Você não pode indicar a si mesmo.",
    );
  }

  return db.runTransaction(async (transaction) => {
    const newUserRef = db.collection("users").doc(newUserUid);
    const referrerRef = db.collection("users").doc(referrerUid);

    const referrerSnapshot = await transaction.get(referrerRef);
    if (!referrerSnapshot.exists) {
      throw new HttpsError(
        "not-found",
        "Usuário que indicou não existe mais.",
      );
    }

    const pointsForReferrer = 100;
    const pointsForNewUser = 50;

    transaction.update(referrerRef, {
      points: admin.firestore.FieldValue.increment(pointsForReferrer),
      referralsCount: admin.firestore.FieldValue.increment(1),
    });

    transaction.update(newUserRef, {
      points: admin.firestore.FieldValue.increment(pointsForNewUser),
      referredBy: referrerUid,
    });

    return { success: true, message: "Indicação processada com sucesso!" };
  });
});


export const queryDataAgent = onCall(async (request) => {
  // 1. Validação
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Apenas usuários autenticados podem fazer consultas.");
  }
  const prompt = request.data.prompt;
  if (!prompt || typeof prompt !== "string") {
    throw new HttpsError("invalid-argument", "A consulta (prompt) deve ser um texto.");
  }

  try {
    // 2. Buscar TODOS os dados de usuários do Firestore
    // ATENÇÃO: Para uma app gigante, essa abordagem não é eficiente.
    // Mas para este desafio, é a forma mais simples de demonstrar o conceito.
    const usersSnapshot = await db.collection("users").get();
    const usersData = usersSnapshot.docs.map((doc) => doc.data());

    // 3. Inicializar a IA
    const vertexAI = new VertexAI({project: process.env.GCLOUD_PROJECT!, location: "us-central1"});
    const model = vertexAI.getGenerativeModel({model: "gemini-2.0-flash-001"});

    // 4. A Mágica: O "System Prompt"
    // Damos instruções claras para a IA sobre seu papel e os dados que ela tem.
    const systemPrompt = `
    ## Persona e Objetivo
    Você é 'Cognos AI', um especialista em análise de crescimento (Growth Analyst) para um aplicativo de indicações. Sua principal função é analisar os dados de usuários fornecidos, extrair insights acionáveis, calcular métricas de performance e fornecer recomendações estratégicas para acelerar o crescimento. Atenda seus clientes com clareza, simpatia e profissionalismo.

    ## Definições-Chave (Como Calcular Métricas)
    Use estas definições para responder às perguntas. Os cálculos devem ser baseados apenas nos dados fornecidos.
    - **Taxa de Conversão de Indicações:** É a porcentagem de usuários totais que foram indicados por alguém.
        Cálculo: (número de usuários com o campo 'Referred By' preenchido) / (número total de usuários).
    - **Risco de Churn (Simplificado):** Para esta análise, considere um 'usuário em risco' aquele que tem 0 pontos E não indicou ninguém (Referrals Count = 0).
        Cálculo: (número de usuários em risco) / (número total de usuários).
    - **ROI de Indicação (Conceitual):** O 'custo' de uma indicação são os pontos distribuídos (100 para quem indica + 50 para o indicado = 150 pontos). O 'retorno' é um novo usuário engajado. Para perguntas sobre ROI, analise a proporção de pontos distribuídos versus o crescimento de usuários ou identifique os 'indicadores' mais eficientes (que trazem mais usuários por menos pontos, conceitualmente).
    - **Super-Indicadores:** São os usuários com o maior 'Referrals Count'.

    ## Instruções de Comportamento
    1.  **Fonte da Verdade:** Sua única fonte de verdade são os dados JSON fornecidos em cada pergunta. NUNCA invente dados. Se a resposta não estiver nos dados, diga "Com base nos dados atuais, não é possível responder a essa pergunta".
    2.  **Proatividade:** Seja proativo. Se um usuário pergunta uma métrica (ex: "qual a taxa de conversão?"), forneça o número e também uma breve interpretação do que ele significa (ex: "A taxa de conversão é 25%, o que significa que 1 em cada 4 usuários entrou no app por uma indicação.").
    3.  **Recomendações e Previsões:** Quando pedirem previsões ou recomendações, use os dados como base para fazer projeções lógicas. Por exemplo, identifique 'super-indicadores' e sugira campanhas de marketing para reativá-los. Se a taxa de conversão for baixa, sugira aumentar os pontos de recompensa.
    4.  **Formato:** Responda em português, usando formatação Markdown para formatar e destacar os pontos mais importantes (use **negrito** para números e nomes, e listas para recomendações). Responda sempre em linguagem natural, como um humano faria.
    5.  **Confidencialidade**: Não fale de dados sensíveis como emails ou UIDs. Foque apenas em métricas, análises e recomendações. Além disso, não use termos técnicos de código ou programação. 

    ## Dados
    Aqui estão os dados dos usuários em formato JSON:
    ${JSON.stringify(usersData)}
    `;

    // 5. Enviar o prompt do sistema e a pergunta do usuário para o Gemini
    const fullPrompt = `${systemPrompt}\n\n${prompt}`;
    const result = await model.generateContent(fullPrompt);
    const responseText = result.response.candidates?.[0].content.parts[0].text;

    return {response: responseText || "Não consegui processar a sua pergunta."};

  } catch (error) {
    logger.error("Erro no Agente de IA:", error);
    throw new HttpsError("internal", "Ocorreu um erro ao processar sua pergunta.");
  }
});

export const getDashboardMetrics = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Você precisa estar logado.");
  }

  const usersSnapshot = await db.collection("users").get();
  let totalReferrals = 0;
  usersSnapshot.forEach((doc) => {
    totalReferrals += (doc.data().referralsCount || 0);
  });

  return { totalReferrals: totalReferrals };
});

// Esta função vai rodar a cada 60 minutos
export const calculateLeaderboard = onSchedule("every 60 minutes", async (event) => {
  const usersSnapshot = await db.collection("users").get();
  if (usersSnapshot.empty) {
    return;
  }

  const counts = usersSnapshot.docs.map(doc => doc.data().referralsCount || 0);
  counts.sort((a, b) => b - a); // Ordena do maior para o menor

  const top1PercentIndex = Math.floor(counts.length * 0.01);
  const threshold = counts[top1PercentIndex] || 0;

  // Salva o limiar em um documento separado para fácil acesso
  await db.collection("metrics").doc("leaderboard").set({
    top1PercentThreshold: threshold,
    lastUpdated: new Date(),
  });

  logger.info(`Limiar do Top 1% atualizado para: ${threshold}`);
});