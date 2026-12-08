# BackEnd

O projeto utiliza o **Firebase** como backend, sem API própria:

- **Realtime Database:** armazena os dados de cada ESP32 em `/telemetria/<ID do ESP32>/atual` e `/telemetria/<ID do ESP32>/historico`.
- **Authentication:** login por e-mail e senha, com uma conta para o ESP32 e contas próprias para quem usa o app.

O ESP32 grava pelo firmware, e o aplicativo lê diretamente do banco pelo SDK do Firebase, depois do login. As regras atuais e o próximo passo de segurança estão em [Arquitetura e segurança](../Documentacao/07-Arquitetura-e-Seguranca.md).

- [Banco de dados](../DB/README.md)
- [Arquitetura e segurança](../Documentacao/07-Arquitetura-e-Seguranca.md)
