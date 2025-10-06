# Elo - Desafio Member-Get-Member com IA

## 📄 Visão Geral do Projeto

Este projeto é uma solução completa para o desafio de desenvolver um aplicativo de indicações ("member-get-member") para acelerar o crescimento orgânico. Construído com **Flutter**, o aplicativo "Elo" permite que usuários se cadastrem, convidem novos membros através de um código único e sejam recompensados através de um sistema de gamificação.

O grande diferencial é o **AI Data Agent "Cognos"**, uma interface de chat que utiliza a IA Generativa do Google (**Gemini**) para permitir que usuários de negócio analisem os dados de performance e obtenham insights estratégicos em linguagem natural, diretamente do app.

## ✨ Funcionalidades Implementadas

O projeto cumpre e expande o escopo de trabalho definido no desafio.

### 📱 Mobile Front-End (Flutter)

  - [x] **Onboarding & Autenticação:** Fluxo completo de cadastro e login com Firebase Authentication, incluindo validação e tratamento de erros.
  - [x] **Geração e Compartilhamento de Código:** Cada usuário recebe um código de indicação único. A funcionalidade de "Copiar para a Área de Transferência" foi implementada para facilitar o compartilhamento.
  - [x] **Dashboard Gamificado:**
      - Exibição em tempo real de pontos e número de indicados.
      - Gráfico de pizza que mostra a contribuição do usuário para o total de indicações.
      - Selo especial de "Super-Indicador" para usuários no top 1% de performance, incentivando o engajamento.

### ☁️ Backend & Data Layer (Firebase)

  - [x] **Lógica de Rastreamento de Indicações:** Uma Cloud Function segura (`processReferral`) valida os códigos de indicação e distribui os pontos de forma atômica e segura, prevenindo fraudes.
  - [x] **Integrações de API:** Integração nativa com os serviços do Firebase (Auth, Firestore) e a API da Vertex AI.
  - [x] **Armazenamento Seguro e Escalável:** Utilização do Cloud Firestore para armazenar os dados dos usuários, garantindo escalabilidade e consultas em tempo real.

### 🤖 AI Data Agent (Gemini & Cloud Functions)

  - [x] **Interface de Linguagem Natural:** Um chat funcional ("Cognos AI") que permite a usuários de negócio fazer perguntas em português e receber análises dos dados do Firestore.
  - [x] **Insights de Performance:** O agente foi instruído com um prompt de sistema detalhado para calcular e interpretar métricas como **taxa de conversão de indicações** e **risco de churn simplificado**.
  - [x] **Previsões e Recomendações:** O agente é capaz de analisar os dados e fornecer recomendações estratégicas para marketing e crescimento, como identificar "Super-Indicadores" e sugerir campanhas de engajamento.
  - [x] **Renderização de Markdown:** As respostas do agente são formatadas com Markdown para melhor legibilidade.

### ✨ Funcionalidades Adicionais

  - [x] **Script de População de Banco de Dados:** Um script local (`npm run populate`) foi criado para gerar 50 usuários de teste com um padrão de indicação realista, facilitando a demonstração e o teste das funcionalidades analíticas.
  - [x] **Cálculo de Leaderboard Automatizado:** Uma Cloud Function agendada (`calculateLeaderboard`) roda periodicamente para calcular o limiar do top 1% de indicadores, garantindo que o status de "Super-Indicador" seja sempre atualizado de forma eficiente.

## 🛠️ Arquitetura e Tecnologias

O projeto utiliza uma arquitetura cliente-servidor desacoplada.

**`[Flutter App]` \<--\> `[Firebase Auth/Firestore]` \<--\> `[Cloud Functions]` \<--\> `[Vertex AI (Gemini)]`**

  * **Frontend:**
      * **Framework:** Flutter
      * **Gerenciamento de Estado:** Riverpod
      * **Componentes de UI:** `fl_chart` (gráficos), `flutter_markdown` (renderização de Markdown).
  * **Backend:**
      * **Plataforma:** Firebase (Authentication, Firestore, Cloud Functions v2)
      * **Linguagem:** TypeScript
  * **Inteligência Artificial:**
      * **Plataforma:** Google Cloud Vertex AI
      * **Modelo:** Gemini (`gemini-2.0-flash-001`)

## 🚀 Como Rodar o Projeto

Siga os passos abaixo para configurar e executar o projeto em seu ambiente local.

### **1. Pré-requisitos**

  - Flutter SDK
  - Node.js (v22 ou superior, recomendado via `nvm`)
  - Firebase CLI (`npm install -g firebase-tools`)
  - Google Cloud CLI (`gcloud`)

### **2. Configuração do Firebase & Google Cloud**

1.  Crie um projeto no **Firebase**.
2.  Habilite os seguintes serviços:
      * **Authentication:** Provedor de "E-mail/Senha".
      * **Firestore Database.**
      * Faça o upgrade do projeto para o plano **Blaze (Pay-as-you-go)**.
3.  No **Google Cloud Console**, para o mesmo projeto, habilite as seguintes APIs:
      * **Vertex AI API**
      * **Cloud Scheduler API**
      * **Cloud Build API** (geralmente ativada com o Blaze).
4.  Gere uma **chave de conta de serviço** (Service Account Key) e salve-a como `functions/service-account-key.json`.
      * **Não se esqueça de adicionar este arquivo ao seu `.gitignore`\!**
5.  No IAM do Google Cloud, dê o papel de **"Vertex AI User"** para a conta de serviço padrão (`[seu-projeto]@appspot.gserviceaccount.com`).

### **3. Configuração do Projeto Local**

1.  Clone o repositório: `git clone [URL_DO_SEU_REPOSITÓRIO]`
2.  Entre na pasta do projeto e instale as dependências do Flutter: `flutter pub get`
3.  Conecte o projeto ao Firebase: `flutterfire configure` (e selecione as plataformas desejadas).
4.  Instale as dependências do backend: `cd functions && npm install`

### **4. Deploy e Execução**

1.  Faça o deploy das Cloud Functions: `firebase deploy --only functions`
2.  Volte para a raiz do projeto: `cd ..`
3.  Selecione um dispositivo (ex: Chrome) e execute o aplicativo: `flutter run`
4.  **(Opcional) Popule o banco de dados** com dados de teste: `cd functions && npm run populate`

## 🎬 Demonstração

[Assista aqui](https://youtu.be/0BgJp-0go2U) a um breve vídeo de demonstração do fluxo completo do aplicativo, desde o cadastro e indicação até a análise de dados com o AI Agent "Cognos".
