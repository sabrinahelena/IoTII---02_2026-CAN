# Banco de dados

## Firebase Realtime Database

O firmware usa uma estrutura JSON:

| Caminho | Operação | Finalidade |
| --- | --- | --- |
| /telemetria/atual | set | Substituir a amostra atual |
| /telemetria/historico | push | Adicionar amostras com chave gerada pelo Firebase |

[telemetria.example.json](telemetria.example.json) exemplifica uma amostra com valores fictícios. O histórico contém várias amostras desse formato, cada uma sob uma chave de push.

O banco já contém amostras reais gravadas pelo ESP32. Os campos observados correspondem a esse exemplo.

O timestamp é texto em UTC-3, não um valor Unix, e não permite filtrar por data no banco. O código não define identificação por veículo ou retenção do histórico.

## Consulta pelo aplicativo

| Dado | Como o app lê |
| --- | --- |
| Estado atual | Escuta `/telemetria/atual` e recebe cada atualização |
| Dia do histórico | Consulta `/telemetria/historico` com `orderByKey`, usando o início e o fim do dia convertidos em chaves de push |

As chaves de push começam pelo horário de criação em milissegundos e ficam em ordem cronológica. Em uma amostra verificada, esse horário ficou a cerca de 1 segundo do campo `timestamp`.

O histórico inteiro não deve ser baixado: um dia inteiro de envio teria cerca de 86 mil amostras, algo em torno de 17 MB por estimativa.

## Acesso e segurança

O firmware e o aplicativo usam autenticação por e-mail e senha. As regras atuais permitem leitura e escrita a qualquer usuário autenticado; a limitação e a proposta de ajuste estão em [Arquitetura e segurança](../Documentacao/07-Arquitetura-e-Seguranca.md#regras-do-banco).

Detalhes dos campos: [Telemetria](../Documentacao/08-Telemetria-CAN-Firebase.md).
