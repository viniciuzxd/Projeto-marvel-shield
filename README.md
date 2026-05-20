# 🛡️ Terminal Tático S.H.I.E.L.D. (Marvel Character Guide)

**Desenvolvedor:** Marcos Vinícius Nascimento Silva  
**Curso:** Sistemas de Informação - UNIFACOL     
**Período:** 5º Período

---

## 📌 Sobre o Projeto

A proposta inicial deste trabalho acadêmico era desenvolver um aplicativo que funcionasse como um **Guia de Personagens da Marvel**, consumindo uma API externa para listar e exibir detalhes de heróis e vilões.

No entanto, para elevar o nível técnico e a imersão do projeto, a ideia foi expandida e reestilizada. O aplicativo foi transformado em um **Terminal Tático da S.H.I.E.L.D.**, adotando uma estética visual de "Cyber-HUD Militar" (dark aesthetic, minimalista e funcional). Mais do que uma simples lista, o sistema simula um painel de inteligência de uma agência de espionagem, onde o usuário atua como um agente monitorando ameaças globais em tempo real.

## ⚠️ Escolha da API (Alternativa Técnica)

Durante a fase de planejamento, a intenção original era utilizar a **API Oficial da Marvel**. Contudo, a integração oficial apresentou restrições que prejudicariam a fluidez do escopo acadêmico, como limites severos de requisições (rate limits), necessidade de geração de hashes complexos para cada chamada e dados frequentemente incompletos para certos personagens.

Como solução alternativa e para focar na construção da interface e na gerência de estado do Flutter, o projeto passou a consumir a **SuperHero API (mantida por akabab no GitHub)**. Ela fornece um JSON estático consolidado (`all.json`) com centenas de personagens, métricas de poder (Powerstats) e biografias consistentes, sendo perfeita para estruturar a lógica de filtros e a identidade do terminal.

## 🤖 Transparência e Uso de IA

Para a evolução e refinamento deste projeto, utilizei o auxílio de Inteligência Artificial (Google Gemini) atuando como um *pair programmer*. O escopo, a arquitetura base e as ideias funcionais (como o radar e o sistema de monitoramento) foram idealizados por mim. A IA foi utilizada de forma transparente para:
* Acelerar a refatoração do *Design System* (aplicando a paleta Dark HUD em todas as telas de forma uniforme).
* Auxiliar na depuração de erros de sintaxe e atualização de métodos depreciados do Flutter.
* Estruturar trechos de repetição de código e gerar os dados simulados (como as coordenadas falsas e mensagens do chat).

Toda a lógica foi lida, compreendida e direcionada por mim, garantindo que o aprendizado prático da disciplina de desenvolvimento mobile fosse o foco principal.

## 🚀 Funcionalidades e Módulos

* **Autenticação de Segurança:** Tela de login imersiva exigindo credencial de acesso militar.
* **Dashboard / Central de Comando:** Visão geral com um "Radar Orbital" animado que detecta vilões aleatórios e exibe atalhos para os módulos principais.
* **Diretório (Banco de Dados):** Listagem completa de personagens com controle segmentado para alternar facilmente entre o Registro de Ameaças (Vilões) e o Diretório de Aliados (Heróis).
* **Dossiê Classificado:** Tela de detalhes do personagem contendo informações vitais, lore/histórico e gráficos de status de combate baseados nos *Powerstats*.
* **Mapa Estratégico:** HUD de varredura que simula a geolocalização de alvos ativos ao redor do globo.
* **Vigilância Ativa (Monitoramento):** Sistema de favoritos utilizando `SharedPreferences` para salvar alvos na memória local do dispositivo.
* **Canal de Comunicações:** Um chat log simulado onde agentes de campo enviam atualizações.
* **Easter Eggs:** Eventos ocultos programados, incluindo uma invasão de sistema pelo protocolo J.A.R.V.I.S. (Stark Industries) e um erro crítico irretirável causado pelo Deadpool.

## 🛠️ Tecnologias Utilizadas

* **Flutter / Dart:** Framework principal para construção da interface e lógica.
* **HTTP:** Pacote para consumo e decodificação do JSON da SuperHero API.
* **SharedPreferences:** Pacote utilizado para a persistência de dados locais (Monitoramento de Alvos).
* **ValueNotifier & AnimationController:** Gerenciamento de estado reativo e animações contínuas (como o radar e atualizações do chat) sem necessidade de pacotes externos como Provider ou GetX.

## 🔀 Controle de Versão e Branches Experimentais

Para manter a integridade da versão principal submetida para avaliação, as implementações mais avançadas e experimentais de UI foram isoladas em branches específicas.

* **`main`**: Branch principal e estável. Contém todos os requisitos do projeto rodando de forma fluida e à prova de falhas. (Versão recomendada para avaliação).
* **`feature/analise-hexagonal`**: Branch de experimentação de interface. Nela, as barras de status tradicionais do Dossiê foram substituídas por um **Gráfico de Radar Hexagonal (Spider Chart)**.
    * *Nota Técnica:* Este gráfico foi construído integralmente do zero utilizando a classe `CustomPainter` nativa do Flutter, desenhando a grade e preenchendo as áreas de poder através de cálculos matemáticos (seno e cosseno), sem a dependência de pacotes externos pesados de renderização de gráficos.

> **Como acessar a branch experimental:**
> No terminal, dentro do diretório do projeto, execute o comando:
> `git checkout feature/analise-hexagonal`

## 📱 Como Executar

1. Certifique-se de ter o Flutter instalado em sua máquina.
2. Clone este repositório.
3. Abra o terminal na pasta do projeto e rode `flutter pub get` para baixar as dependências.
4. Execute o projeto com `flutter run` (Recomendado rodar em emulador Android/iOS ou dispositivo físico).
5. *Nota:* A credencial de acesso da S.H.I.E.L.D. no painel inicial é **2704**.

---
> *"A diferença entre heróis e vilões é apenas quem está contando a história."* — Arquivos da S.H.I.E.L.D.