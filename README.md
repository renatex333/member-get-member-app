# Desafio Member-Get-Member com IA

Este projeto é a minha solução para o desafio de desenvolvimento de um aplicativo de indicações (member-get-member) com um agente de dados baseado em IA.

## Descrição

O aplicativo, construído em Flutter, permite que usuários se cadastrem, recebam um código de indicação único e ganhem pontos ao indicar novos membros. O diferencial do projeto é o **AI Data Agent**, uma interface de chat que permite consultar os dados de crescimento do aplicativo em linguagem natural.

## Tecnologias Utilizadas

* **Frontend:** Flutter
* **Backend:** Firebase (Authentication, Firestore, Cloud Functions)
* **Inteligência Artificial:** Google Cloud Vertex AI (Modelo Gemini)
* **Gerenciamento de Estado:** Riverpod

## Arquitetura

A solução é dividida em um aplicativo cliente (Flutter) e um backend serverless (Firebase). A lógica de negócios crítica, como a validação de indicações e a distribuição de pontos, é processada de forma segura em uma Cloud Function para prevenir fraudes. O AI Agent também opera através de uma Cloud Function, que consulta os dados do Firestore e usa a API do Gemini para gerar respostas.

## Como Rodar o Projeto

1.  Clone o repositório.
2.  Configure um projeto no Firebase e habilite Authentication (Email/Senha), Firestore e o plano Blaze.
3.  Configure a Vertex AI API no Google Cloud.
4.  Execute `flutterfire configure` para conectar o app ao seu projeto Firebase.
5.  Navegue até a pasta `functions` e rode `npm install`.
6.  Faça o deploy das Cloud Functions com `firebase deploy --only functions`.
7.  Execute o aplicativo Flutter (`flutter run`).
