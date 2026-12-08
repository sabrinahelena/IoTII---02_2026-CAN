# Acompanhamento do projeto

## Estado em 05/11/2026

Não foram encontradas issues cadastradas no GitHub. O quadro GitHub Projects não foi confirmado. As tarefas abaixo são modelos para cadastro, não cards já publicados.

Não atribuir conclusão pela existência de código: registrar testes e evidências antes de encerrar as tarefas. Responsáveis e prazos serão definidos pelo grupo.

## Desenvolver aplicativo Android

Implementar o app no Android Studio para apresentar dados e histórico do veículo.

- [x] Executar o projeto no ambiente Android.
- [x] Registrar telas e instruções de execução.
- [x] Exibir os campos confirmados pelo grupo.
- [x] Implementar login, cadastro e recuperação de senha.
- [x] Tratar ausência de dados e erros no código.
- [ ] Testar ausência de dados e erros no app.
- [x] Publicar o código do aplicativo, sem arquivos de configuração privados.

## Salvar informações CAN no Firebase

Validar a persistência implementada no firmware.

- [x] Compilar e executar o firmware com configuração local.
- [x] Comprovar set em /telemetria/atual e push em /telemetria/historico.
- [ ] Publicar no repositório a versão do firmware com médias de 30 s e caminho por ESP32.
- [ ] Evitar os eventos zerados gravados quando o ESP32 liga.
- [ ] Registrar resultados dos callbacks e amostras sem credenciais.
- [ ] Restringir a escrita à conta do ESP32 e testar acessos permitidos/negados.
- [ ] Definir a retenção do histórico.

## Corrigir e validar as leituras

Confirmar se os sinais do veículo estão corretos.

- [ ] Investigar 128 km/h com o carro parado.
- [ ] Testar com o carro em movimento.
- [ ] Comparar RPM, velocidade, temperatura e combustível com o painel.
- [ ] Testar partida, funcionamento, desligamento e perda de sinal.

## Disponibilizar informações para consulta

Definir o acesso do app ao Firebase, sem API própria.

- [x] Definir a estratégia de autenticação e consulta.
- [x] Documentar o contrato dos campos.
- [x] Registrar exemplo de consulta sem identificadores privados.
- [ ] Configurar e testar regras de leitura.
- [x] Separar os dados por ESP32 (`/telemetria/<ID do ESP32>`) e ler no app pelo cadastro do veículo.
- [x] Registrar no banco o vínculo entre usuário e ESP32 (`/usuarios/<uid>/veiculo`).
- [ ] Aplicar esse vínculo nas regras do banco.

## Coletar informações pelo aplicativo

Integrar o app à consulta dos dados do Firebase.

- [x] Consultar estado atual e histórico.
- [x] Apresentar os dados nas telas.
- [x] Tratar carregamento, falhas e falta de dados no código.
- [ ] Registrar evidência do fluxo integrado, com capturas de Informações, Relatório e Histórico.
- [ ] Testar a atualização em tempo real com o ESP32 ligado.

## Documentar projeto e sprints

Manter código, arquitetura, campos e evidências coerentes.

- [x] Publicar firmware sem configurações privadas e anexar documentação técnica.
- [x] Registrar limitações de TLS, sinais não testados e testes pendentes.
- [x] Registrar a sprint 2 e anexar os slides.
- [ ] Registrar critérios, slides e evidências da sprint 3.
- [ ] Cadastrar issues e organizar quadro com responsáveis definidos pelo grupo.

## Pendência técnica de segurança

Corrigir e testar validação do certificado TLS antes de considerar a segurança de comunicação concluída. Restringir a escrita no banco, conforme [Arquitetura e segurança](07-Arquitetura-e-Seguranca.md#regras-do-banco). Esses itens também devem ser acompanhados pelo grupo.
