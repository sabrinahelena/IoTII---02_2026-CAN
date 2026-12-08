# Telemetria CAN e Firebase

Base: código enviado por Gabriela e [documentação técnica do grupo](documentacao_telemetria_veicular_can_firebase.pdf). Os índices dos bytes abaixo começam em zero.

## Sinais interpretados

| Campo | ID CAN | Origem e interpretação implementada |
| --- | --- | --- |
| painel.ignicao | 0x3C3 | Byte 0 igual a 0x20 ou 0xA0; expira após 2,5 s |
| painel.combustivel_pct | 0x6E3 | Byte 4; valores acima de 100 ignorados |
| motor.rpm | 0x281 | ((byte 4 & 0x3F) << 8) \| byte 5 |
| motor.velocidade_kmh | 0x180 | bruto = (byte 1 << 8) \| byte 2; zero até 24576; acima disso, (bruto - 24576)/16, com divisão inteira |
| motor.tempArref_c | 0x380 | Byte 3 sem conversão adicional |
| motor.freio | 0x180 | Bit 7 do byte 0 |
| motor.status | Derivado | desligado, partida ou em_funcionamento |

Os IDs, escalas e unidades correspondem à interpretação do código enviado, não a uma tabela universal para qualquer veículo. A temperatura é tratada como °C na implementação; a escala precisa ser confirmada no veículo.

## Ar-condicionado: não testado

O código também calcula `motor.arCondicionado` a partir do bit 7 do byte 2 do ID 0x281 e envia esse campo ao Firebase. O PDF o omite por falta de testes. A versão publicada preserva esse comportamento, mas o campo não deve ser apresentado como validado.

## Formato e armazenamento

- `timestamp`: texto DD/MM/AAAA HH:MM:SS, com NTP em UTC-3.
- `/telemetria/atual`: substituição pelo estado mais recente via set.
- `/telemetria/historico`: novas amostras por push.
- Intervalo de envio: 1 segundo, quando o Firebase está pronto.

Esse é o comportamento do código publicado. A versão em uso em dezembro de 2026, ainda não publicada, grava de outro jeito, conforme observado no banco em 05/12/2026:

- Caminho próprio por placa: `/telemetria/<ID do ESP32>/atual` e `/telemetria/<ID do ESP32>/historico`, com o campo `esp_id` ("ESP32_" seguido do endereço MAC).
- `tipo: "media_30s"`: média dos últimos 30 s, gravada a cada 30 s.
- `tipo: "evento_estado"`: gravado quando o estado do motor muda, com valores instantâneos e o campo `evento` (partida, em_funcionamento ou desligado).
- `motor.freio` passou a ser um número (0 quando não acionado no período); o significado exato deve ser confirmado no código novo.
- Quando o ESP32 liga, antes do primeiro pacote CAN, ele grava vários eventos com todos os valores zerados, alternando partida e desligado.
- Monitor Serial: aproximadamente 250 ms.
- [JSON ilustrativo completo](../DB/telemetria.example.json), com valores fictícios.

## Regras de estado

- O código inicia o estado partida ao detectar passagem de RPM zero para RPM ≥ 300, quando não está em partida.
- Após mais de 2 s em partida com leitura positiva, classifica como em_funcionamento.
- RPM zero por mais de 1,2 s leva ao estado desligado.
- Mais de 2,5 s sem heartbeat válido desativa a ignição.
- Ignição desligada ou timeout de RPM acima de 1,5 s após algum pacote zera RPM/velocidade e desativa freio/ar-condicionado.
- Temperatura e combustível não são zerados por esse timeout.

Ausência de comunicação pode ser classificada como desligamento. Valores mantidos em memória não comprovam leitura recente. Não há indicadores de frescor por sinal nesta versão.

## Problemas de leitura conhecidos

### Velocidade com o carro parado

O sistema já mostrou **128 km/h com o carro parado**. A causa ainda não foi confirmada, e o sistema ainda não foi testado com o carro em movimento.

Pela fórmula atual, 128 km/h corresponde a um valor bruto entre 0x6800 e 0x680F, ou seja, um único bit (0x0800) acima do limite de 24576 (0x6000). Hipótese a verificar: esse bit pode indicar outra informação, e não velocidade. O próximo passo é registrar os bytes do ID 0x180 no Monitor Serial e comparar com o painel, parado e em movimento.

Enquanto isso, a velocidade não deve ser considerada validada. O aplicativo exibe o valor recebido, então o erro também pode afetar a velocidade máxima no Relatório e no Histórico. Um pico de 128 km/h ainda ultrapassa o limite padrão de 120 km/h do app.
