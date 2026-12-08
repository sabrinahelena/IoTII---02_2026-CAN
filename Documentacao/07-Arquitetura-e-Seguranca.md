# Arquitetura de rede, comunicação e segurança

## Fluxo

```mermaid
flowchart TD
 V["Veículo: rede CAN"] --> C["MCP2515"]
 C -->|"SPI"| E["ESP32"]
 E -->|"Wi-Fi e Internet: TLS"| F["Firebase Realtime Database"]
 N["Servidores NTP"] -->|"Sincronização de horário"| E
 F -->|"Internet: TLS, após login"| A["Aplicativo Android"]
```

| Trecho | Configuração ou estado |
| --- | --- |
| CAN → MCP2515 | 50 kbit/s e oscilador de 8 MHz no firmware |
| MCP2515 → ESP32 | SPI; CS GPIO 5; INT GPIO 4; demais pinos a documentar |
| ESP32 → rede | Wi-Fi com SSID/senha privados |
| ESP32 → Firebase | Cliente TLS e FirebaseClient; autenticação por e-mail/senha |
| ESP32 → NTP | pool.ntp.org e time.nist.gov; UTC-3 |
| Firebase → aplicativo | SDK do Firebase; escuta do estado atual e consulta do histórico por dia, depois do login |

## Segurança presente no código

- Autenticação Firebase com e-mail/senha, no firmware e no aplicativo.
- Senha de quem usa o app armazenada e validada pelo Firebase, sem ficar no aplicativo.
- Recuperação de senha por e-mail, com mensagem que não revela quais e-mails têm cadastro.
- Uso de cliente TLS na comunicação com o Firebase.
- Credenciais e identificadores de ambiente separados em arquivo local excluído do versionamento na versão preparada para publicação.

## Limitações e próximos passos

### Certificado TLS

A chamada `set_ssl_client_insecure_and_buffer(ssl_client)` desativa a validação do certificado. Não é correto apresentar a conexão como plenamente autenticada e segura: falta comprovar a identidade do servidor. Corrigir essa configuração conforme a versão da biblioteca e testar a validação de certificados.

### Regras do banco

Na consulta de 04/11/2026, as regras eram `".read": "auth != null"` e `".write": "auth != null"`. Como o cadastro no app é aberto, qualquer pessoa que criar uma conta pode ler, alterar ou apagar a telemetria. O próprio console do Firebase alerta sobre isso.

Proposta, ainda não aplicada: só a conta do ESP32 escreve, e quem está logado só lê.

```json
{
  "rules": {
    ".read": false,
    ".write": false,
    "telemetria": {
      ".read": "auth != null",
      ".write": "auth.uid === 'UID_DA_CONTA_DO_ESP32'"
    }
  }
}
```

Aplicar e testar com o ESP32 ligado: um UID incorreto impede a gravação. Depois, validar também o formato e os limites dos dados.

### Separação por veículo

Desde dezembro de 2026, cada ESP32 grava em um caminho próprio, `/telemetria/<ID do ESP32>`. O app guarda o veículo de cada conta, com o ID do ESP32, em `/usuarios/<uid>/veiculo` e lê só esse ESP32. Isso separa os dados, mas ainda não protege: as regras atuais deixam qualquer conta logada ler qualquer ESP32 e qualquer `/usuarios`. Falta aplicar o vínculo nas regras.

Proposta para quando o grupo for apertar as regras (testar antes com o ESP32 ligado):

```json
{
  "rules": {
    ".read": false,
    ".write": false,
    "usuarios": {
      "$uid": {
        ".read": "auth.uid === $uid",
        ".write": "auth.uid === $uid"
      }
    },
    "telemetria": {
      ".write": "auth.uid === 'UID_DA_CONTA_DO_ESP32'",
      "$esp": {
        ".read": "root.child('usuarios/' + auth.uid + '/veiculo/esp_id').val() === $esp"
      }
    }
  }
}
```

### Rede CAN

O código usa `MCP_NORMAL`, sem chamadas explícitas para transmitir quadros. Modo normal não equivale a escuta passiva: não afirmar isolamento do barramento ou operação listen-only. A instalação elétrica e o comportamento no veículo ainda precisam de validação.

### Configurações privadas

Copiar `secrets.example.h` para `secrets.h` apenas localmente. Não enviar o arquivo preenchido nem o arquivo original com configurações reais. A exclusão do Git evita publicação; não criptografa os dados dentro do firmware.

### Dados e disponibilidade

Não há fila offline ou retentativa por amostra explícita no código. Wi-Fi ausente pode bloquear a inicialização. Temperatura e combustível preservam os últimos valores após timeout, sem marcador de atualização. O timestamp pode ser inválido se o NTP falhar. O histórico não tem retenção definida. O aplicativo indica quando o dispositivo está offline e trata o timestamp inválido; os testes dessas situações ainda precisam ser registrados.

## Evidências para a apresentação

Mostrar configuração de autenticação e regras do banco sem expor contas, senhas ou identificadores privados. Separar os controles implementados das correções planejadas. Evidências ainda precisam ser adicionadas pelo grupo.
