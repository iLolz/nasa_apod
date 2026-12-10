# Arquitetura do Projeto NASA APOD

## Visão Geral

O app consome a API NASA APOD para exibir uma galeria paginada de imagens e vídeos astronômicos, com tela de detalhes para cada item. A estrutura segue uma separação em camadas entre apresentação, domínio, dados e infraestrutura compartilhada.

## Estrutura Atual

```text
lib/
├── main.dart
└── src/
    ├── core/
    │   ├── services/
    │   └── utils/
    ├── data/
    │   ├── data_source/
    │   ├── models/
    │   └── repository/
    ├── di/
    ├── domain/
    │   ├── entities/
    │   ├── repositories/
    │   └── usecase/
    └── presentation/
        ├── details/
        │   └── widgets/
        └── home/
            └── widgets/
```

## Fluxo de Dados

```text
UI -> HomeCubit -> ApodImagesUsecase -> ImagesRepository
                                        |-> ImagesLocalDataSource
                                        |-> ImagesDataSource
```

Resumo do fluxo:

- `bootstrap()` monta o grafo em `AppScope` e publica o use case com `RepositoryProvider`
- `HomeCubit` solicita imagens ao use case com a janela já guardada no estado
- o use case pede os itens ao contrato `ImagesRepository`, que vive no domínio, e ordena do mais recente para o mais antigo
- a implementação consulta o cache local por janela histórica
- lista vazia, leitura inválida ou janela que inclui o dia APOD atual seguem para a API
- a resposta remota é convertida em modelos, persistida quando o disco aceita, e transformada em entidades
- falha ao salvar o cache não descarta a resposta remota

## Camadas

### Presentation

Responsável por renderização, interação do usuário e transições de tela.

Pontos relevantes:

- [home_page.dart](../lib/src/presentation/home/home_page.dart) decide entre loading inicial, erro inicial e conteúdo carregado.
- [home_state.dart](../lib/src/presentation/home/home_state.dart) usa um único estado explícito com:
  - `HomeStatus`
  - `pagination`
  - `images`
  - `error`
- [home_cubit.dart](../lib/src/presentation/home/home_cubit.dart) controla o carregamento inicial, a paginação e o texto de erro mostrado na UI.
- A lista principal usa renderização lazy com slivers para evitar build/layout de todos os cards de uma vez.
- [details_media.dart](../lib/src/presentation/details/widgets/details_media.dart) concentra a lógica de hero da imagem, placeholder estável, imagem HD e vídeo em 16:9.
- [error_panel.dart](../lib/src/presentation/home/widgets/error_panel.dart) padroniza a UI de erro em forma de card com alerta e ação de retry.

### Domain

Responsável pelas regras centrais da aplicação.

Pontos relevantes:

- [apod_image.dart](../lib/src/domain/entities/apod_image.dart) representa o item de APOD com semântica explícita:
  - `previewUrl`
  - `contentUrl`
  - `ApodMediaType`
  - `copyright` opcional
  - `date` como `DateTime`; a formatação `dd/MM/yyyy` fica na apresentação
- [pagination.dart](../lib/src/domain/entities/pagination.dart) define janelas de 10 dias inclusivos. O fim da primeira janela é o dia civil de `America/New_York`.
- [images_repository.dart](../lib/src/domain/repositories/images_repository.dart) é o contrato usado pelo caso de uso. A implementação fica na camada de dados.
- [apod_images_usecase.dart](../lib/src/domain/usecase/apod_images_usecase.dart) carrega imagens e as ordena da mais recente para a mais antiga.

### Data

Responsável por acesso a dados remotos, cache local e mapeamento.

Pontos relevantes:

- [images_data_source_impl.dart](../lib/src/data/data_source/images_data_source_impl.dart) faz a chamada HTTP com Dio, traduz falhas de transporte, 403, 429 e 5xx para `NetworkException`, e tenta 429/5xx mais uma vez.
- O parsing do payload JSON acontece em isolate secundária com `Isolate.run(...)` para reduzir trabalho na main isolate.
- O cache local usa arquivo JSON onde `dart:io` existe e memória no web, escolhido por import condicional.
- [images_repository_impl.dart](../lib/src/data/repository/images_repository_impl.dart) faz a orquestração entre cache local e fonte remota.
- [apod_image_model.dart](../lib/src/data/models/apod_image_model.dart) faz serialização, desserialização e conversão para entidade. Vídeo persiste `url` e `thumbnail_url` de forma simétrica à API.
- [pagination_model.dart](../lib/src/data/models/pagination_model.dart) é um DTO. Ele não estende a entidade.

## Injeção de Dependências

O grafo é montado em [app_scope.dart](../lib/src/di/app_scope.dart) e chamado por `bootstrap()` em [main.dart](../lib/main.dart). Não há service locator. O composition root fica fora de `core/` porque conhece as implementações de dados.

`MyApp` publica `ApodImagesUsecase` com `RepositoryProvider`. `HomePage` cria um `HomeCubit` novo com `BlocProvider` e `context.read<ApodImagesUsecase>()`. Cada página recebe o próprio cubit.

`apiKey` e `baseUrl` são obrigatórios. Sem eles, `AppScope.create()` lança `ConfigurationException` antes de `runApp`.

Objetos criados no grafo:

- `Dio`
- `ImagesDataSource`
- `ImagesLocalDataSource`
- `ImagesRepository` (contrato de domínio, implementação de dados)
- `ApodImagesUsecase`

## Estado da Home

O estado da tela principal não usa mais herança entre subclasses de estado. Em vez disso, usa um objeto único com `status` explícito.

Estados suportados:

- `initial`
- `initialLoading`
- `loaded`
- `loadingMore`
- `initialError`
- `loadMoreError`

Isso evita acoplamento implícito de renderização por `is` checks e deixa as transições mais fáceis de testar.

## Estratégia de Cache

Atualmente existem dois tipos de cache:

- cache de bytes de imagem via `cached_network_image`
- cache de metadados APOD via `ImagesLocalDataSource`

O cache local de metadados:

- no Android, iOS, desktop e testes usa o diretório de suporte da aplicação
- no web guarda a mesma janela em memória, porque o cache de arquivo depende de `dart:io`
- salva arquivos JSON por `startDate`, `endDate` e `thumbs`, com datas `YYYY-MM-DD`
- trata lista vazia como ausência de cache
- não reutiliza a janela que inclui o dia APOD atual
- pula item inválido em vez de invalidar a janela inteira
- se o arquivo estiver corrompido, a leitura falha e o repositório busca na rede

## Tratamento de Erros

Exceções técnicas:

```text
BaseException
├── UsecaseException
├── NetworkException
├── DataSourceException
└── RepositoryException
```

Erros de UI:

- `HomeErrorType.network`
- `HomeErrorType.parsing`
- `HomeErrorType.unknown`

A apresentação converte o tipo da exceção em um `HomeError` e mostra uma mensagem em português. O texto técnico da exceção não chega à UI.

Timeout, falha de conexão, 403, 429 e 5xx viram `HomeErrorType.network`. Falhas de parsing e das camadas de dados/domínio viram `HomeErrorType.parsing`.

## Performance

Melhorias já aplicadas:

- parsing remoto em isolate
- feed com renderização lazy
- throttling do trigger de paginação
- thumbnails menores para a lista
- espaço estável no topo da tela de detalhes para evitar layout shift

## Qualidade

O projeto possui cobertura automatizada para:

- entidades e use cases
- cubit, estado e continuidade das janelas de paginação
- data source remoto, cache em arquivo e cache em memória
- repositório, incluindo falha de cache e janela do dia atual
- widget tests da home, de `DetailsMedia` e de `DetailsPage`
- bootstrap, configuração obrigatória e composição do grafo

Comandos usados no dia a dia:

```bash
flutter analyze
flutter test
flutter test --coverage
```

## Dependências Principais

| Pacote | Versão | Propósito |
|--------|--------|-----------|
| `dio` | `^5.11.1` | Cliente HTTP |
| `bloc` | `^9.2.1` | Gerenciamento de estado |
| `flutter_bloc` | `^9.1.1` | Integração com Flutter e providers |
| `equatable` | `^2.1.0` | Comparação de objetos |
| `cached_network_image` | `^4.0.0` | Cache e carregamento de imagens |
| `intl` | `^0.20.2` | Formatação de datas |
| `path_provider` | `^2.1.6` | Diretório para cache local |
| `youtube_player_flutter` | `^10.0.1` | Reprodução de vídeos |

## Plataformas

Android, iOS e desktop são os alvos com cache em arquivo. O web compila o cache em memória. A reprodução de YouTube continua limitada no web por causa do player nativo.
