# Monitoramento Veicular utilizando Rede CAN

**Disciplina:** IoT II  
**Semestre:** 2º semestre de 2026  
**Campus/unidade, curso e orientador:** a confirmar.

## Integrantes

- Gabriela Almeida
- Victoria Barbosa
- Sabrina Ferreira

## Resumo

O projeto propõe acompanhar o funcionamento diário do veículo por meio da coleta de informações da rede CAN, armazenamento e visualização em aplicativo. O firmware utiliza ESP32 e MCP2515 e implementa leitura e interpretação de mensagens, conexão Wi-Fi e envio ao Firebase Realtime Database, onde já há amostras reais gravadas.

Os sinais contemplados são RPM, velocidade, temperatura do líquido de arrefecimento, ignição, combustível, freio e estado do motor. O ar-condicionado também está no código, mas permanece não testado. O aplicativo, em Flutter, tem login pelo Firebase Authentication e lê os dados do banco. O sistema ainda não foi testado com o carro em movimento e há problemas de leitura em aberto, como 128 km/h com o carro parado.

## Arquitetura de rede e comunicação

**Veículo (CAN) → MCP2515 (SPI) → ESP32 → Wi-Fi/Internet → Firebase Realtime Database → aplicativo Android**

A arquitetura mantém o fluxo apresentado na sprint 1. O firmware está configurado para CAN a 50 kbit/s, oscilador do MCP2515 de 8 MHz, CS no GPIO 5 e INT no GPIO 4. Esses parâmetros devem corresponder ao hardware e veículo utilizados.

Cada ESP32 grava em um caminho próprio: o estado atual em `/telemetria/<ID do ESP32>/atual` e novas amostras em `/telemetria/<ID do ESP32>/historico`. A versão atual do firmware envia a média dos últimos 30 s e um registro a cada mudança de estado do motor. A data/hora é obtida por NTP em UTC-3. Depois do login, o aplicativo lê o ESP32 informado no cadastro do veículo, acompanha o estado atual em tempo real e consulta o histórico por dia.

## Situação do projeto

| Etapa | Situação |
| --- | --- |
| Sprint 1 | Apresentada: problema, proposta e arquitetura |
| Sprint 2 | Apresentada: firmware, estrutura dos dados, telas do app e autenticação |
| Sprint 3 | Em preparação: gravação de dados reais e leitura pelo aplicativo |

A existência de código não comprova execução ou aprovação de testes. O que já foi observado e o que falta testar estão em [Testes](Documentacao/04-Testes.md).

## Segurança

As configurações privadas ficam em um arquivo local `secrets.h`, excluído do versionamento. O repositório oferece apenas `secrets.example.h` com valores fictícios.

O firmware utiliza autenticação Firebase por e-mail/senha. A versão recebida chama `set_ssl_client_insecure_and_buffer`, desativando a validação do certificado TLS: essa limitação permanece no código e deve ser corrigida e testada. As regras do banco permitem leitura e escrita a qualquer usuário autenticado, e o cadastro no app é aberto; restringir a escrita é um próximo passo. Consulte [Arquitetura e segurança](Documentacao/07-Arquitetura-e-Seguranca.md).

## Objetivos

- Coletar e interpretar parâmetros da rede CAN.
- Armazenar estado atual e histórico.
- Disponibilizar dados para consulta pelo aplicativo.
- Apresentar o comportamento do veículo ao motorista.

## Organização do repositório

| Área | Conteúdo |
| --- | --- |
| [Código do equipamento](Codigo/README.md) | Firmware ESP32 e configuração local |
| [BackEnd](Back/README.md) | Acesso aos dados via Firebase |
| [FrontEnd](Front/README.md) | Área preservada do template |
| [Aplicativo](App/README.md) | Código do app Android em Flutter, telas, situação e como rodar |
| [Banco de dados](DB/README.md) | Estrutura e exemplos de telemetria |
| [Manual de utilização](Manual/manual%20de%20utilização.md) | Instruções de uso do aplicativo |

## Apresentações

- [Sprint 1](Apresentacao/Sprint%201/README.md)
- [Sprint 2](Apresentacao/Sprint%202/README.md)
- [Sprint 3](Apresentacao/Sprint%203/README.md)
- [Vídeos e fotos](Apresentacao/Videos_fotos/README.md)

## Documentação

- [Introdução e proposta](Documentacao/01-Introducão.md)
- [Metodologias ágeis](Documentacao/02-Metodologias%20Ágeis.md)
- [Desenvolvimento](Documentacao/03-Desenvolvimento.md)
- [Testes](Documentacao/04-Testes.md)
- [Conclusão](Documentacao/05-Conclusão.md)
- [Referências](Documentacao/06-Referências.md)
- [Arquitetura e segurança](Documentacao/07-Arquitetura-e-Seguranca.md)
- [Campos de telemetria](Documentacao/08-Telemetria-CAN-Firebase.md)
- [Documentação técnica enviada pelo grupo](Documentacao/documentacao_telemetria_veicular_can_firebase.pdf)

## Acompanhamento

O histórico de commits já registra a documentação da proposta e da sprint 1. As [issues](https://github.com/sabrinahelena/IoTII---02_2026-CAN/issues) ainda precisam ser cadastradas; os modelos estão em [Tarefas](Documentacao/09-Acompanhamento.md). O quadro GitHub Projects permanece a configurar.
