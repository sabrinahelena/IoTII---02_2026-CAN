# Aplicativo

**Telemetria Inteligente** é o aplicativo Android do projeto. Ele mostra os dados que o ESP32 grava no Firebase.

O código está em [telemetria_can](telemetria_can).

## Tecnologias

- Flutter e Dart, com desenvolvimento no Android Studio.
- Firebase Authentication: login por e-mail e senha.
- Firebase Realtime Database: leitura da telemetria.
- Firebase Realtime Database: veículo de cada conta, em `/usuarios/<uid>/veiculo`.
- SQLite local: limite de velocidade e resumo de dias passados.
- Provider: gerenciamento de estado.

## Telas

| Tela | Conteúdo | Situação |
| --- | --- | --- |
| Login e cadastro | E-mail e senha, com erros em português | Testado |
| Recuperação de senha | E-mail de redefinição enviado pelo Firebase, no login e no Perfil | Testado |
| Informações | RPM, temperatura, velocidade, status do motor, ignição, freio, combustível e aviso de online/offline | Exibindo dados reais; atualização em tempo real ainda a testar com o ESP32 ligado |
| Relatório | Máximo, média e mínimo do dia escolhido | Implementado; teste com dados reais a registrar |
| Histórico | Limite de velocidade, velocidade máxima do dia e eventos de ignição | Implementado; teste com dados reais a registrar |
| Dispositivo | Online/offline, última leitura e configuração do ESP32 | Implementado; teste com dados reais a registrar |
| Perfil | Dados da conta e do veículo cadastrado | Implementado |
| Mapa | Aviso "Em breve", pois o hardware não tem GPS | Funcionalidade futura |
| Sobre | Descrição do projeto e integrantes | Implementado |

## Como os dados são lidos

- **Dispositivo do veículo:** o app lê o ESP32 informado no cadastro do veículo (campo "ID do dispositivo"), em `/telemetria/<ID do ESP32>`. Sem veículo cadastrado, as telas pedem o cadastro.
- **Estado atual:** depois do login, o app escuta `/telemetria/<ID do ESP32>/atual` e atualiza a tela a cada gravação, que traz a média dos últimos 30 s.
- **Online/offline:** o dispositivo aparece como offline quando não há amostra recente, depois de 75 segundos (mais de dois envios perdidos).
- **Histórico:** o app baixa só as amostras do dia escolhido e calcula o resumo no celular. O resumo de dias passados fica guardado, para não baixar de novo.
- **Médias e eventos:** o relatório usa só as médias de 30 s; os registros de evento (mudança de estado do motor) entram nos eventos de ignição. As amostras zeradas gravadas quando o ESP32 liga, antes do primeiro pacote CAN, são ignoradas.
- **Eventos de ignição:** são deduzidos comparando amostras seguidas. Se o dia começa com uma partida, ela também conta.
- **Horário:** as telas usam UTC-3, o mesmo fuso do firmware.

## Limitações

- Não testado com o carro em movimento.
- O app exibe os valores recebidos sem filtrar leituras incorretas, como [128 km/h com o carro parado](../Documentacao/08-Telemetria-CAN-Firebase.md#problemas-de-leitura-conhecidos).
- O veículo de cada conta fica no Firebase, mas as regras do banco ainda não usam esse vínculo: qualquer conta logada consegue ler qualquer ESP32 se souber o ID.
- Como os valores são médias de 30 s, picos curtos (por exemplo, a velocidade máxima) não aparecem.
- O campo de ar-condicionado é lido, mas não é mostrado, porque o sinal não foi testado.

## Como rodar

O arquivo `google-services.json` não é versionado, porque o repositório é público. Sem ele, o app não compila.

1. Instale o Flutter e o Android Studio, e crie um emulador Android.
2. No projeto Firebase, registre um app Android com o pacote `br.edu.iotii.telemetriacan`.
3. Baixe o `google-services.json` e coloque em `telemetria_can/android/app/`.
4. Rode os comandos abaixo a partir de `App/telemetria_can`:

```bash
flutter pub get
flutter run
```

Para rodar os testes automatizados, use `flutter test`.

Instruções de uso: [Manual](../Manual/manual%20de%20utilização.md).
