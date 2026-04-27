## 📱 Exercícios Implementados

1. **Perfil de Usuário (JSON)**
   - Interface para capturar e exibir nome e e-mail.
   - Os dados são salvos localmente em um arquivo `.json`.
   - Carregamento automático das informações ao reiniciar o app.

2. **Gerenciador de Despesas (JSON)**
   - Permite adicionar despesas informando descrição e valor.
   - Histórico de gastos salvo e recuperado através de um arquivo JSON único.
   - Exibição do valor total acumulado.

3. **Registro de Frequência / Lista de Presença (SQLite)**
   - Inserção de nomes para registro de presença.
   - Persistência dos dados utilizando um banco de dados local com `sqflite`.
   - Opção para limpar a lista ou remover registros individuais.

4. **Controle de Estoque (SQLite)**
   - Sistema simples para gerenciar mercadorias (nome e quantidade).
   - Operações completas de CRUD (Criar, Ler, Atualizar, Excluir) utilizando banco de dados SQLite.
   - Busca em tempo real na lista de produtos.

## 🛠️ Tecnologias e Pacotes Utilizados

- **Flutter / Dart**
- **[path_provider](https://pub.dev/packages/path_provider):** Para encontrar os caminhos corretos no sistema de arquivos do dispositivo (usado nos exercícios de JSON).
- **[sqflite](https://pub.dev/packages/sqflite):** Plugin do SQLite para Flutter (usado nos exercícios de banco de dados).
- **[sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi):** Suporte ao SQLite para execução em ambientes Desktop (Windows, macOS, Linux).

## 🚀 Como executar o projeto

- Baixe as dependências:

```bash
flutter pub get
```

- Execute o aplicativo (em um emulador, dispositivo físico ou desktop):

```bash
flutter run
```
