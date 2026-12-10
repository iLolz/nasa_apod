# NASA APOD - Visão Geral do Projeto

## 📱 Sobre o Aplicativo

O **NASA APOD** é um aplicativo Flutter que exibe as imagens astronômicas do dia da NASA (Astronomy Picture of the Day). O usuário pode navegar por uma lista de imagens, ver detalhes completos e assistir vídeos relacionados.

## 🎯 Funcionalidades

### Implementadas
- ✅ Listagem de imagens com scroll infinito
- ✅ Paginação por período de datas (10 dias por vez)
- ✅ Visualização de detalhes da imagem
- ✅ Suporte a vídeos do YouTube
- ✅ Cache de imagens
- ✅ Tratamento de erros com retry
- ✅ Animações de transição (Hero)

### Possíveis Melhorias Futuras
- ⬜ Sistema de favoritos
- ⬜ Busca por data específica
- ⬜ Compartilhamento de imagens
- ⬜ Download de imagens em HD
- ⬜ Modo offline completo (o cache atual guarda metadados por janela, não os bytes das imagens)
- ⬜ Tema claro/escuro
- ⬜ Internacionalização (i18n)

## 🏗️ Arquitetura

O projeto segue **Clean Architecture** com as seguintes camadas:

```
┌──────────────────────────────────────┐
│           Presentation               │  UI, Cubits, States
├──────────────────────────────────────┤
│             Domain                   │  Entities, UseCases
├──────────────────────────────────────┤
│              Data                    │  Models, Repositories, DataSources
├──────────────────────────────────────┤
│              Core                    │  Services, Utils
└──────────────────────────────────────┘
```

## 📂 Estrutura de Pastas

```
lib/
├── main.dart
└── src/
    ├── core/
    │   ├── services/
    │   └── utils/
    ├── data/
    │   ├── data_source/
    │   ├── models/
    │   └── repository/          # ImagesRepositoryImpl
    ├── di/
    │   └── injection_container.dart
    ├── domain/
    │   ├── entities/
    │   ├── repositories/        # contrato ImagesRepository
    │   └── usecase/
    └── presentation/
        ├── home/
        │   ├── home_cubit.dart
        │   ├── home_page.dart
        │   ├── home_state.dart
        │   └── widgets/
        └── details/
            ├── details_page.dart
            └── widgets/
```

## 🛠️ Stack Tecnológica

| Categoria | Tecnologia |
|-----------|------------|
| Framework | Flutter >= 3.44, pinado em 3.47.4 |
| Linguagem | Dart >= 3.12 |
| Gerenciamento de Estado | BLoC/Cubit |
| Injeção de Dependências | GetIt |
| Cliente HTTP | Dio |
| Cache de Imagens | cached_network_image |
| Player de Vídeo | youtube_player_flutter |
| Comparação de Objetos | Equatable |
| Formatação de Datas | intl |

## 🚀 Como Executar

### Pré-requisitos
- Flutter 3.13.1 ou superior
- API Key da NASA (obter em https://api.nasa.gov)

### Configuração

1. Clone o repositório
2. Execute `flutter pub get`
3. Crie o arquivo `.vscode/launch.json`:

```json
{
  "configurations": [
    {
      "name": "Debug mode",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": [
        "--dart-define",
        "apiKey=SUA_API_KEY",
        "--dart-define",
        "baseUrl=https://api.nasa.gov/"
      ]
    }
  ]
}
```

4. Execute o projeto pelo VS Code ou:

```bash
flutter run --dart-define=apiKey=SUA_API_KEY --dart-define=baseUrl=https://api.nasa.gov/
```

## 📊 Fluxo de Dados

```
1. bootstrap() registra dependências no GetIt
2. HomePage resolve HomeCubit e chama getImages()
3. HomeCubit emite status initialLoading
4. ApodImagesUsecase.call() usa o contrato do domínio
5. ImagesRepositoryImpl lê o cache da janela ou chama a API
6. Resposta JSON → ApodImageModel.fromMap()
7. Model → ApodImage via toEntity()
8. Use case ordena do mais recente para o mais antigo
9. HomeCubit emite status loaded e avança a janela
10. UI atualiza via BlocBuilder
```

## 🔗 Links Úteis

- [NASA APOD API](https://api.nasa.gov/)
- [Documentação Flutter](https://docs.flutter.dev/)
- [BLoC Library](https://bloclibrary.dev/)
- [GetIt Package](https://pub.dev/packages/get_it)
