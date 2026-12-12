# PetCare

Aplicativo desenvolvido com Flutter e Dart para auxiliar tutores na organização e no acompanhamento dos cuidados de seus animais de estimação.

## Sobre o projeto

O PetCare surgiu da necessidade de organizar informações importantes sobre os animais de estimação em um único lugar.

O aplicativo permite cadastrar animais, registrar cuidados e acompanhar a evolução do peso, facilitando a rotina dos tutores.

### Objetivo

Desenvolver uma aplicação mobile que facilite o gerenciamento das informações e dos cuidados dos animais de estimação, utilizando armazenamento local.

### Público-alvo

Tutores de animais de estimação que desejam organizar informações e acompanhar os cuidados de seus pets.

## Funcionalidades

- Cadastro de animais de estimação.
- Edição e exclusão dos dados dos pets.
- Listagem dos animais cadastrados.
- Pesquisa de pets pelo nome.
- Visualização dos detalhes de cada animal.
- Cadastro, consulta, edição e exclusão de cuidados.
- Registro de peso com data da medição.
- Gráfico de evolução do peso dos animais.
- Armazenamento local dos dados.
- Validação dos campos dos formulários.
- Mensagens de carregamento, sucesso e erro.

## Tecnologias utilizadas

- Flutter
- Dart
- shared_preferences
- fl_chart

## Telas do aplicativo

### Tela inicial

Apresenta os animais cadastrados, permite pesquisar pelo nome e acessar o cadastro dos pets.

![Tela inicial](image.png)


### Cadastro de pets

Permite cadastrar e editar informações dos animais.

![Cadastro de pet](image-1.png)

### Detalhes do pet

Apresenta as informações do animal, o histórico de cuidados e o acompanhamento do peso por meio de um gráfico.

![Detalhes](image-2.png)

## Fluxo de telas

O diagrama apresenta os caminhos de navegação entre as telas do aplicativo.

![Fluxo de telas](image-3.png)

## Recurso adicional: gráfico de evolução do peso

O PetCare possui um recurso adicional de acompanhamento do peso dos animais, desenvolvido com o pacote `fl_chart`.

O usuário pode registrar uma medição de peso e sua respectiva data. Os registros são armazenados localmente e apresentados em um gráfico, permitindo visualizar a evolução do animal ao longo do tempo.

Esse recurso contribui para o acompanhamento dos pets e amplia as funcionalidades do aplicativo.

Referência: https://pub.dev/packages/fl_chart

## Organização do projeto

O código está organizado em pastas para separar modelos, serviços, telas e componentes visuais.

```text
lib/
├── main.dart
├── models/
│   ├── pet.dart
│   ├── cuidado.dart
│   └── regist_peso.dart
├── services/
│   ├── pet_services.dart
│   ├── cuidado_services.dart
│   └── peso_services.dart
├── screens/
│   ├── home_screen.dart
│   ├── pet_screen.dart
│   └── pet_details.dart
└── widgets/
    ├── pet_card.dart
    └── cuidado_card.dart
```

### Modelos

- `Pet`: representa os animais cadastrados.
- `Cuidado`: representa os cuidados registrados para cada animal.
- `RegistroPeso`: representa as medições de peso dos pets.

### Serviços

- `PetService`: gerencia os dados dos animais.
- `CuidadoService`: gerencia os registros de cuidados.
- `RegistroPesoService`: gerencia o histórico de peso.

### Widgets reutilizáveis

- `PetCard`: apresenta os animais na listagem.
- `CuidadoCard`: apresenta os registros de cuidados.

## Persistência de dados

O projeto utiliza persistência local por meio do pacote `shared_preferences`.

A aplicação implementa operações de cadastro, consulta, edição e exclusão de registros.

Na versão Web, os dados ficam armazenados localmente no navegador utilizado. 


## Como executar o projeto

### Pré-requisitos

- Flutter instalado.
- Dart instalado.
- Visual Studio Code ou outra IDE compatível.
- Google Chrome.

### Passos para execução

1. Clone o repositório:

```bash
git clone https://github.com/taisgraminho/PetCareMobile.git
```

2. Acesse a pasta:

```bash
cd petcare
```

3. Instale as dependências:

```bash
flutter pub get
```

4. Execute o aplicativo:

```bash
flutter run -d chrome
```

Para verificar a instalação do Flutter, utilize:

```bash
flutter doctor
```

**Versão do Flutter:** 3.47.5

**Plataforma:** Flutter Web (Google Chrome)

## Dependências principais

- `shared_preferences`: armazenamento local dos dados.
  https://pub.dev/packages/shared_preferences

- `fl_chart`: criação do gráfico de evolução do peso.
  https://pub.dev/packages/fl_chart

## Limitações conhecidas

- Os dados são armazenados localmente e não são sincronizados entre dispositivos.
- A remoção dos dados do armazenamento do navegador pode ocasionar perda dos registros na versão Web.
- O aplicativo não possui integração com serviços externos ou API REST.

## Considerações finais

Durante o desenvolvimento foram trabalhados composição de widgets, navegação entre telas, gerenciamento de estado, formulários com validação, programação assíncrona, manipulação de dados e persistência local. O projeto também incorpora um recurso adicional de visualização gráfica para auxiliar no acompanhamento histórico.

## Trabalho desenvolvido por:
Taís Graminho Haefliger

## 🎥 Vídeo de apresentação

[\[Link do vídeo\]](https://youtu.be/lj1I26i5YCs)

