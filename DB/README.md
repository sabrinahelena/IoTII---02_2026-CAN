# Banco de dados

## Firebase Realtime Database

Cada ESP32 grava em um caminho próprio, identificado por `esp_id` ("ESP32_" seguido do endereço MAC da placa):

| Caminho | Operação | Finalidade |
| --- | --- | --- |
| /telemetria/<ID do ESP32>/atual | set | Substituir a amostra atual |
| /telemetria/<ID do ESP32>/historico | push | Adicionar amostras com chave gerada pelo Firebase |

Cada amostra tem um campo `tipo`:

| tipo | Quando é gravado | Valores |
| --- | --- | --- |
| media_30s | A cada 30 s | Média do período |
| evento_estado | Quando o estado do motor muda | Instantâneos, com o campo `evento` (partida, em_funcionamento ou desligado) |

Até novembro de 2026, o firmware gravava uma amostra por segundo direto em `/telemetria/atual` e `/telemetria/historico`, sem `esp_id` nem `tipo`. Esses caminhos ainda guardam as amostras antigas, mas o app não os lê mais.

[telemetria.example.json](telemetria.example.json) exemplifica uma amostra com valores fictícios. O histórico contém várias amostras desse formato, cada uma sob uma chave de push.

O banco já contém amostras reais gravadas pelo ESP32 nesse formato, observadas em 05/12/2026. Nelas, `motor.freio` veio como número (0 quando não acionado), e não mais como true/false.

Quando o ESP32 liga, antes do primeiro pacote CAN, ele grava alguns eventos com todos os valores zerados, alternando partida e desligado. O app ignora essas amostras.

O timestamp é texto em UTC-3, não um valor Unix, e não permite filtrar por data no banco. Não há retenção definida para o histórico.

## Consulta pelo aplicativo

| Dado | Como o app lê |
| --- | --- |
| Estado atual | Escuta `/telemetria/<ID do ESP32>/atual` e recebe cada atualização |
| Dia do histórico | Consulta `/telemetria/<ID do ESP32>/historico` com `orderByKey`, usando o início e o fim do dia convertidos em chaves de push |

As chaves de push começam pelo horário de criação em milissegundos e ficam em ordem cronológica. Em uma amostra verificada, esse horário ficou a cerca de 1 segundo do campo `timestamp`.

O histórico inteiro não deve ser baixado, porque só cresce. Com médias de 30 s, um dia inteiro de envio teria cerca de 2.900 amostras, além dos eventos.

## Veículo de cada usuário

O app guarda o veículo da conta logada em `/usuarios/<uid>/veiculo`, com os campos `marca`, `modelo`, `ano`, `placa` e `esp_id`. O `esp_id` diz de qual ESP32 o app lê a telemetria. Cada conta vê só o próprio veículo, em qualquer celular.

## Acesso e segurança

O firmware e o aplicativo usam autenticação por e-mail e senha. As regras atuais permitem leitura e escrita a qualquer usuário autenticado; a limitação e a proposta de ajuste estão em [Arquitetura e segurança](../Documentacao/07-Arquitetura-e-Seguranca.md#regras-do-banco).

Detalhes dos campos: [Telemetria](../Documentacao/08-Telemetria-CAN-Firebase.md).
