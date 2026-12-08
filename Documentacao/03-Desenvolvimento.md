# Desenvolvimento

## Estado atual

A sprint 1 apresentou a proposta. Na sprint 2, Gabriela enviou firmware de telemetria CAN/Firebase e documentação dos campos, e o aplicativo ganhou suas primeiras telas e a autenticação. Na sprint 3, o ESP32 passou a gravar amostras reais no Firebase, e o aplicativo passou a ler esses dados.

O sistema ainda não foi testado com o carro em movimento, e há problemas de leitura em aberto, como 128 km/h com o carro parado.

## Materiais

O firmware usa ESP32 e MCP2515. A proposta inclui cabo OBD-II, regulador de tensão e conversor de nível lógico. O esquema de ligação completo e os modelos dos demais componentes ainda precisam ser anexados.

## Arquitetura

Veículo (CAN) → MCP2515 → SPI → ESP32 → Wi-Fi/Internet → Firebase Realtime Database → aplicativo Android.

A comunicação CAN está configurada para 50 kbit/s, com oscilador de 8 MHz. CS = GPIO 5; INT = GPIO 4. O MCP2515 opera em modo normal no código; não deve ser descrito como modo listen-only.

## Desenvolvimento do hardware

### Montagem

O esquema elétrico, alimentação, compatibilidade de níveis e registros da montagem ainda devem ser documentados pelo grupo.

### Código

O [firmware](../Codigo/telemetria_firebase/telemetria_firebase.ino) interpreta cinco IDs CAN. Os campos e fórmulas estão em [Telemetria](08-Telemetria-CAN-Firebase.md).

O código acompanha temporizadores para partida, rotação zero, perda de mensagens de RPM e ausência de heartbeat da ignição. A saída serial é programada para aproximadamente 250 ms.

As configurações privadas foram separadas em `secrets.h`, arquivo local não versionado. Foi corrigido o delimitador de comentário da primeira linha do arquivo recebido. A lógica de coleta e a configuração TLS da versão original foram preservadas.

## Armazenamento e acesso aos dados

O firmware usa FirebaseClient, autenticação por e-mail/senha e Firebase Realtime Database. Cada ciclo de envio agenda duas operações:
- `set` em `/telemetria/atual`, substituindo a amostra anterior;
- `push` em `/telemetria/historico`, adicionando uma amostra.

O intervalo é de 1 segundo, condicionado a `app.ready()`. Isso não garante persistência de toda amostra. Os callbacks reportam resultados e erros.

As duas operações já foram observadas no banco, com amostras de 02/11/2026.

A versão do firmware em uso em dezembro de 2026, ainda não publicada no repositório, mudou o envio: cada ESP32 grava em `/telemetria/<ID do ESP32>/atual` e `/telemetria/<ID do ESP32>/historico`, com a média dos últimos 30 s e um registro a cada mudança de estado do motor. Amostras nesse formato foram observadas em 05/12/2026. A forma de consulta está em [Banco de dados](../DB/README.md).

## Desenvolvimento do aplicativo

### Interface

O aplicativo tem telas de login e cadastro, Informações, Relatório, Histórico, Dispositivo, Perfil, Sobre e Mapa, esta última como funcionalidade futura. As telas e sua situação estão em [Aplicativo](../App/README.md); capturas constam nos [slides da sprint 2](../Apresentacao/Sprint%202/Sprint%202%20-%20Monitoramento%20Veicular%20CAN.pdf).

### Código

O aplicativo usa Flutter e Dart, Firebase Authentication para login, Firebase Realtime Database para a telemetria e SQLite para dados locais. O código está em [App/telemetria_can](../App/telemetria_can).

## Comunicação entre app e hardware

O ESP32 envia dados ao Firebase por Wi-Fi/Internet, e o aplicativo lê esses dados depois do login. Não há conexão direta entre o app e o ESP32 nem backend próprio.

O app lê o ESP32 informado no cadastro do veículo: escuta `/telemetria/<ID do ESP32>/atual` em tempo real e consulta `/telemetria/<ID do ESP32>/historico` por dia. O cadastro do veículo fica só no celular; o vínculo entre usuário e ESP32 ainda não está no banco.

## Soluções implementadas e pendências

| Necessidade | Solução presente no código | Pendência |
| --- | --- | --- |
| Interpretar mensagens CAN | Seleção por ID e extração de bytes/bits | Corrigir velocidade incorreta com o carro parado; validar significado e escala no veículo |
| Distinguir partida e funcionamento | Estados e temporizadores | Testar transições |
| Tratar ausência de sinais | Timeouts de ignição e RPM | Distinguir falha de comunicação de desligamento real |
| Guardar dados recentes e passados | Estado atual e histórico no Firebase | Definir retenção |
| Associar horário às amostras | NTP com UTC-3; o app trata horário inválido usando o horário da chave de push | Testar falha de sincronização |
| Saber se os dados são recentes | App compara o horário da amostra com o atual e mostra offline depois de 75 s | Testar com o ESP32 ligado e desligado |
| Separar os dados por veículo | Cada ESP32 grava em `/telemetria/<ID do ESP32>`; o app usa o ID do cadastro do veículo | Registrar o vínculo usuário–ESP32 no banco e aplicar nas regras |
| Reduzir o volume do histórico | Firmware grava médias de 30 s e eventos de estado | Picos curtos não aparecem nas médias |
| Amostras zeradas quando o ESP32 liga | App ignora amostras sem nenhum dado CAN | Corrigir no firmware |
| Consultar o histórico sem baixar tudo | Filtro por chave de push e resumo de dias passados guardado no celular | Registrar teste com dados reais |
| Conhecer eventos de ignição | App compara amostras seguidas e usa os eventos de estado gravados pelo firmware | Registrar teste; o desligamento se perde se o ESP32 desligar junto com o carro |
| Mostrar informações ao motorista | Aplicativo Android com dados do Firebase | Testar com o carro em movimento |
| Controlar o acesso | Firebase Authentication no ESP32 e no app | Restringir a escrita à conta do ESP32 |

As soluções são avanços do projeto; não constituem comprovação de inovação inédita ou de diagnóstico automático de falhas.
