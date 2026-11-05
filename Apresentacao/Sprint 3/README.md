# Sprint 3

**Situação:** em preparação. Esta sprint apresenta a evolução em relação à [sprint 2](../Sprint%202/README.md).

Os critérios de avaliação e os slides desta sprint ainda serão registrados pelo grupo.

## Resumo da evolução

O ESP32 passou a gravar dados reais no Firebase, e o aplicativo passou a ler esses dados. Na sprint 2, o banco estava criado, o envio estava em testes e o app mostrava "Aguardando dados do dispositivo".

O sistema ainda **não foi testado com o carro em movimento** e ainda há problemas de leitura. Por exemplo, o app já mostrou **128 km/h com o carro parado**.

## Próximos passos da sprint 2 e situação atual

| Previsto nos slides da sprint 2 | Situação | Observação |
| --- | --- | --- |
| Integrar o ESP32 ao Firebase | Realizado | Dados presentes em `/telemetria/atual` e `/telemetria/historico` |
| Popular o banco com amostras reais | Realizado em parte | Amostras de 02/11/2026, das 11:56:50 às 13:32:46; ainda sem carro em movimento |
| Conectar o aplicativo ao banco | Realizado em parte | Tela Informações exibindo dados reais; Relatório e Histórico implementados, com teste ainda a registrar |
| Mapear dados para novas funcionalidades do app | Implementado | Status do motor, freio, combustível, relatório diário e eventos de ignição |
| Deixar o hardware mais compacto e organizado | Sem registro nesta atualização | O grupo deve confirmar |

## Novidades no aplicativo

- Leitura em tempo real de `/telemetria/atual` depois do login.
- Indicação de dispositivo online ou offline, com data e hora da última leitura.
- Relatório diário com máximo, média e mínimo de RPM, velocidade e temperatura.
- Histórico com velocidade máxima do dia e eventos de ignição deduzidos das amostras.
- Busca do histórico só do dia escolhido e resumo de dias passados guardado no celular.

## Soluções encontradas

| Problema | Solução |
| --- | --- |
| `/telemetria/atual` mantém o último valor com o ESP32 desligado | O app compara o horário da amostra com o horário atual e mostra "offline" |
| O timestamp em texto (DD/MM/AAAA) não permite filtrar por data no banco | Filtro pelo horário contido nas chaves de push do Firebase |
| O histórico cresce uma amostra por segundo | O app baixa só o dia escolhido e guarda o resumo dos dias passados |
| O firmware não grava eventos de ignição | O app compara amostras seguidas e identifica quando a ignição muda |
| RPM zerado e temperatura retida distorcem as médias | RPM e velocidade consideram só o motor ligado; temperatura, só a ignição ligada |

## Problemas e limitações atuais

- **Velocidade incorreta:** 128 km/h com o carro parado. Detalhes em [Telemetria](../../Documentacao/08-Telemetria-CAN-Firebase.md#problemas-de-leitura-conhecidos).
- **Carro em movimento:** ainda não testado.
- **Segurança das regras:** qualquer usuário logado pode ler e escrever no banco, e o cadastro no app é aberto.
- **TLS no firmware:** a validação de certificado continua desativada na versão publicada.
- **Um único veículo:** os dados não são separados por veículo ou usuário, e o cadastro de veículo no app não altera os dados exibidos.
- **Mapa:** funcionalidade futura, pois o hardware não tem GPS.

## Material

- [Slides da sprint 2](../Sprint%202/Sprint%202%20-%20Monitoramento%20Veicular%20CAN.pdf)
- [Aplicativo](../../App/README.md)
- [Testes](../../Documentacao/04-Testes.md)
- [Arquitetura e segurança](../../Documentacao/07-Arquitetura-e-Seguranca.md)
- [Acompanhamento](../../Documentacao/09-Acompanhamento.md)
