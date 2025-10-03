import {VertexAI} from "@google-cloud/vertexai";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import * as admin from "firebase-admin";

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
      Você é um assistente de análise de dados para um aplicativo de indicações.
      Sua única tarefa é responder perguntas com base EXCLUSIVAMENTE nos dados JSON a seguir.
      Não invente informações. Se a resposta não estiver nos dados, diga "Não tenho informações sobre isso".
      Responda de forma curta e direta em português.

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