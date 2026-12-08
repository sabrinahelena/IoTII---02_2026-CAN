# Testes do projeto

## Evidências disponíveis

| Data | Observação | Evidência |
| --- | --- | --- |
| 02/11/2026 | ESP32 gravou amostras no Firebase, das 11:56:50 às 13:32:46 | Dados no console do Firebase, consultados em 04/11/2026. Não foi confirmado se a gravação foi contínua |
| 05/11/2026 | Tela Informações exibiu dados do banco no emulador | Observação da Sabrina; captura ainda a anexar |
| Sprint 2 | Login, cadastro e recuperação de senha funcionaram no emulador | [Slides da sprint 2](../Apresentacao/Sprint%202/Sprint%202%20-%20Monitoramento%20Veicular%20CAN.pdf) |
| 04/11/2026 | 13 testes automatizados passaram: leitura do timestamp, filtro por chave de push, resumo do dia e eventos de ignição | [Testes do aplicativo](../App/telemetria_can/test/telemetry_data_test.dart), com dados simulados e uma chave real do banco |

O firmware já foi executado, mas falta confirmar se a versão executada é igual à publicada em [Código](../Codigo/README.md).

## Problemas encontrados

- **Velocidade incorreta:** o sistema mostrou 128 km/h com o carro parado. Detalhes em [Telemetria](08-Telemetria-CAN-Firebase.md#problemas-de-leitura-conhecidos).
- **Carro em movimento:** ainda não testado. Os valores de velocidade não devem ser considerados validados.

## Plano de validação

| Teste | Resultado esperado | Situação |
| --- | --- | --- |
| Compilação | Dependências e tipos do cliente SSL resolvidos | Firmware executado; confirmar versão |
| Leitura CAN | Receber IDs esperados com o hardware configurado | Com dados recebidos; registro por ID pendente |
| Sinais do veículo | Comparar RPM, velocidade, temperatura, combustível e freio com referência | Pendente; velocidade com erro |
| Carro em movimento | Velocidade e RPM coerentes com o painel do veículo | Não testado |
| Estados/timeout | Verificar partida, funcionamento, RPM zero e perda de heartbeat | Evidência pendente |
| Firebase | Confirmar atualização de atual e novas entradas no histórico | Dados observados no banco |
| Falha Wi-Fi/Firebase | Registrar comportamento e perda de amostras | Pendente |
| NTP indisponível | Identificar timestamp inválido | Tratado no app; teste real pendente |
| Autorização | Negar acessos indevidos conforme regras do banco | Regras atuais não restringem a escrita; ajuste e teste pendentes |
| Certificado TLS | Validar servidor com configuração apropriada | Correção e teste pendentes |
| Login e recuperação de senha | Entrar, cadastrar e receber o e-mail de redefinição | Realizado |
| App: estado atual | Exibir a última amostra do banco | Observado; captura pendente |
| App: tempo real | Atualizar a tela enquanto o ESP32 envia | Pendente, com ESP32 ligado |
| App: online/offline | Mudar de estado quando o ESP32 para de enviar (75 s sem amostra) | Implementado; teste pendente |
| App: veículo por conta | Duas contas no mesmo celular veem cada uma só o próprio veículo | Implementado; teste pendente |
| App: formato de dezembro | Ler médias de 30 s, eventos de estado e freio numérico; ignorar amostras zeradas ao ligar | Testes automatizados com a sequência real de 05/12/2026; teste no app pendente |
| App: Relatório e Histórico | Mostrar o resumo e os eventos de um dia com dados | Implementado; teste com dados reais a registrar |
| Ar-condicionado | Confirmar sinal no veículo | Não testado, conforme documentação |

Para cada teste, registrar data, ambiente, procedimento, resultado observado e evidência sem credenciais. A mensagem “telemetria enviada” ocorre após agendar operações: conferir callbacks e registros do banco antes de afirmar sucesso.
