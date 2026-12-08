## Instruções de utilização

### Preparar o dispositivo

Siga a [configuração do firmware](../Codigo/README.md) e ligue o ESP32 ao veículo pelo cabo OBD-II. O dispositivo envia os dados ao Firebase pelo Wi-Fi configurado no firmware.

### Usar o aplicativo

1. Abra o aplicativo **Telemetria Inteligente**.
2. Toque em **Cadastre-se** e crie uma conta, ou entre com uma conta existente.
3. No menu (☰), abra **Perfil** e cadastre o veículo. No campo **ID do dispositivo**, informe o ID do ESP32: `ESP32_` seguido do endereço MAC da placa. Sem isso, o app não sabe de qual ESP32 ler os dados.
4. Na tela **Informações**, acompanhe RPM, temperatura, velocidade, status do motor, ignição, freio e combustível. Os valores são a média dos últimos 30 s. O aviso no topo indica se o dispositivo está online. Se estiver offline, os valores são os da última leitura.
5. No menu (☰), acesse:
   - **Relatório:** máximo, média e mínimo do dia. Use o calendário para trocar o dia.
   - **Histórico:** limite de velocidade, velocidade máxima do dia e eventos de ignição.
   - **Dispositivo:** situação do ESP32 e última leitura.
   - **Perfil:** dados da conta, veículo e alteração de senha.
   - **Sobre:** informações do projeto.
   - **Sair:** encerra a sessão.
6. Se esquecer a senha, digite o e-mail na tela de login e toque em **Esqueceu sua senha?**. O link de redefinição chega por e-mail.

### Atenção

- O sistema ainda não foi testado com o carro em movimento, e a velocidade pode aparecer incorreta. Veja os [problemas conhecidos](../Documentacao/08-Telemetria-CAN-Firebase.md#problemas-de-leitura-conhecidos).
- O app mostra os dados do ESP32 informado no cadastro do veículo. Esse cadastro fica salvo na sua conta e aparece em qualquer celular em que você entrar.
- Como os valores são médias de 30 s, picos curtos, como a velocidade máxima, não aparecem.
- O mapa ainda não está disponível.
