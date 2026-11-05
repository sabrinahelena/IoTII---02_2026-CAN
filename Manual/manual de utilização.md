## Instruções de utilização

### Preparar o dispositivo

Siga a [configuração do firmware](../Codigo/README.md) e ligue o ESP32 ao veículo pelo cabo OBD-II. O dispositivo envia os dados ao Firebase pelo Wi-Fi configurado no firmware.

### Usar o aplicativo

1. Abra o aplicativo **Telemetria Inteligente**.
2. Toque em **Cadastre-se** e crie uma conta, ou entre com uma conta existente.
3. Na tela **Informações**, acompanhe RPM, temperatura, velocidade, status do motor, ignição, freio e combustível. O aviso no topo indica se o dispositivo está online. Se estiver offline, os valores são os da última leitura.
4. No menu (☰), acesse:
   - **Relatório:** máximo, média e mínimo do dia. Use o calendário para trocar o dia.
   - **Histórico:** limite de velocidade, velocidade máxima do dia e eventos de ignição.
   - **Dispositivo:** situação do ESP32 e última leitura.
   - **Perfil:** dados da conta, veículo e alteração de senha.
   - **Sobre:** informações do projeto.
   - **Sair:** encerra a sessão.
5. Se esquecer a senha, digite o e-mail na tela de login e toque em **Esqueceu sua senha?**. O link de redefinição chega por e-mail.

### Atenção

- O sistema ainda não foi testado com o carro em movimento, e a velocidade pode aparecer incorreta. Veja os [problemas conhecidos](../Documentacao/08-Telemetria-CAN-Firebase.md#problemas-de-leitura-conhecidos).
- O sistema acompanha um único veículo: toda conta vê os mesmos dados, e cadastrar um veículo não altera o que é exibido.
- O mapa ainda não está disponível.
