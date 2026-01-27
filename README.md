# DindinUp — App de Gerenciamento Financeiro Pessoal (Flutter)

O **DindinUp** é um aplicativo mobile de **controle financeiro pessoal**, focado em registrar receitas e despesas, organizar por categorias e gerar **relatórios** com exportação em **PDF** e **CSV**.  
Este projeto foi desenvolvido para **portfólio**, aplicando boas práticas de arquitetura (**MVVM**) e persistência local com **SQLite**.

---

## Destaques do projeto

- Arquitetura **MVVM** com separação clara de responsabilidades
- Gerenciamento de estado com **Provider**
- Persistência local usando **SQLite (sqflite)**
- Relatórios com resumo do período + listagem de transações
- Exportação de dados em **PDF** e **CSV**
- Gráficos usando **fl_chart**
- Compartilhamento de arquivos com **share_plus**

---

## Prints das telas

<table align="center">
  <tr>
    <td align="center">
      <img src="assets/screenshorts/home.jpg" width="220" /><br/>
      <sub><b>Home</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/transacoes_lista.jpg" width="220" /><br/>
      <sub><b>Transações (Lista)</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/transacao_form.jpg" width="220" /><br/>
      <sub><b>Transações (Form)</b></sub>
    </td>
  </tr>

  <tr>
    <td align="center">
      <img src="assets/screenshorts/categorias.jpg" width="220" /><br/>
      <sub><b>Categorias</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/metas.jpg" width="220" /><br/>
      <sub><b>Metas</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/relatorios.jpg" width="220" /><br/>
      <sub><b>Relatórios</b></sub>
    </td>
  </tr>

  <tr>
    <td align="center">
      <img src="assets/screenshorts/exportacao.jpg" width="220" /><br/>
      <sub><b>Exportação (PDF/CSV)</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/orcamento.jpg" width="220" /><br/>
      <sub><b>Orçamento / Config.</b></sub>
    </td>
    <td align="center">
      <img src="assets/screenshorts/recorrencias.jpg" width="220" /><br/>
      <sub><b>Recorrências</b></sub>
    </td>
  </tr>
</table>



---

## Funcionalidades

- [x] Cadastro de receitas e despesas
- [x] Categorias para organizar transações
- [x] Metas financeiras
- [x] Recorrências (lançamentos recorrentes)
- [x] Relatórios por período com resumo (receitas, despesas, saldo)
- [x] Gráficos (visão geral)
- [x] Exportação para PDF
- [x] Exportação para CSV
- [x] Compartilhamento do arquivo exportado

---

## Arquitetura (MVVM)

O app foi construído utilizando **MVVM (Model–View–ViewModel)** para manter o projeto escalável e fácil de manter.

### Como o MVVM foi aplicado

- **View (`lib/view/...`)**
    - Contém as telas e componentes de UI.
    - Ex.: `home_view.dart`, `transacao_lista_view.dart`, `relatorio_view.dart`.

- **ViewModel (`lib/viewmodel/...`)**
    - Gerencia o estado da tela e regras de apresentação.
    - Expõe métodos para a View (ex.: carregar lista, filtrar período, exportar PDF/CSV).
    - Notifica a UI via **Provider**.

- **Model (`lib/models/...`)**
    - Define as entidades do domínio (ex.: `Transacao`, `Categoria`).
    - Inclui mapeamentos necessários para persistência.

- **Repositories (`lib/repositories/...`)**
    - Isola o acesso a dados (CRUD no banco, consultas, filtros).
    - Mantém a ViewModel desacoplada da camada de dados.

- **Services (`lib/services/...`)**
    - Serviços auxiliares e regras específicas, como:
        - `exportacao_pdf_servico.dart` (geração de PDF)
        - `exportacao_csv_servico.dart` (geração de CSV)
        - `formatacao_servico.dart` (datas, moeda etc.)

---

## Persistência de dados (SQLite / sqflite)

O armazenamento é feito localmente usando **SQLite** através do package **sqflite**, permitindo:

- Uso offline
- Leitura e escrita rápidas
- Controle total sobre consultas por período, categoria, tipo e recorrência

A estrutura de dados segue o padrão:
- Tabela de **transações** (data, tipo, valor, descrição, idCategoria, etc.)
- Tabela de **categorias**
- (Opcional) tabelas auxiliares para **metas**, **recorrências** e configurações

---

## Tecnologias e dependências

Principais packages usados:

- `provider` — gerenciamento de estado
- `sqflite` — banco de dados SQLite
- `path` / `path_provider` — suporte a caminhos e arquivos
- `intl` — formatação de datas e moeda
- `pdf` — geração de relatórios em PDF
- `csv` — exportação de dados para CSV
- `fl_chart` — gráficos
- `share_plus` — compartilhamento de arquivos exportados

---

## Estrutura de pastas (resumo)

lib/
 core/
 data/
 models/
 repositories/
 view/
 viewmodels/
 app.dart
 main.dart


---

## Como executar o projeto

### Requisitos
- Flutter instalado e configurado
- Android Studio/VS Code
- Emulador ou dispositivo físico

### Passos

```bash
# 1) Clonar o repositório
git clone https://github.com/LeandrooEloi/App-controle-financeiro.git

# 2) Entrar na pasta
cd https://github.com/LeandrooEloi/App-controle-financeiro.git

# 3) Baixar dependências
flutter pub get

# 4) Rodar o app
flutter run
````
### Autor
Leandro Oliveira
GitHub: https://github.com/LeandrooEloi

LinkedIn: https://www.linkedin.com/in/leandro-eloi-a9b1443a9/


