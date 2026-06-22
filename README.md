<div align="center">
  <h1>ShortLink</h1>
  <p><strong>Encurtador de URLs construído com Ruby on Rails 8.</strong></p>
  <p>Geração de código curto com Base62, redirecionamento e contador de cliques atômico.</p>
</div>

<div align="center">
  <img src="docs/home.png" alt="Tela inicial do ShortLink" width="640" />
</div>

---

## Visão geral

O ShortLink transforma URLs longas em códigos curtos, redireciona o visitante para o
destino original e contabiliza cada acesso. O foco do projeto não é o CRUD em si, e sim
as decisões de lógica e performance por trás dele:

- **Geração de código sem colisão** — o código curto é derivado do `id` do registro
  via Base62, em vez de sorteio aleatório. Como cada `id` é único, o código também é,
  sem precisar consultar o banco para checar duplicidade. A operação é `O(log₆₂ n)`.
- **Contador de cliques atômico** — cada acesso incrementa o contador com um
  `UPDATE ... SET clicks_count = clicks_count + 1` no banco, evitando a race condition
  clássica de ler, somar em memória e gravar de volta.
- **Lookup indexado** — o `short_code` tem índice único, então a resolução do redirect
  é uma busca logarítmica, não uma varredura de tabela.

## Como funciona o código curto (Base62)

O alfabeto Base62 usa `0-9`, `a-z` e `A-Z` (62 caracteres). O `id` numérico do link é
codificado nesse alfabeto, gerando uma string curta e única:

```
id 1.000.000  ->  "4c92"   (4 caracteres)
id 100.000.000 -> "6LaA0"  (5 caracteres)
```

Um deslocamento fixo (`62³`) é somado ao `id` antes da codificação para que todo código
tenha no mínimo 4 caracteres — evitando códigos triviais como `1` ou `2` nos primeiros
registros. A lógica vive em [`app/services/base62.rb`](app/services/base62.rb) e é
totalmente reversível (`decode(encode(n)) == n`).

## Telas

<table>
  <tr>
    <td width="60%" valign="top" align="center">
      <strong>Página inicial</strong><br/><br/>
      <img src="docs/home.png" alt="Página inicial" />
    </td>
    <td width="40%" valign="top" align="center">
      <strong>Estatísticas</strong><br/><br/>
      <img src="docs/estatisticas.png" alt="Estatísticas de um link" />
    </td>
  </tr>
</table>

## Funcionalidades

- Encurtamento de URLs com normalização automática (adiciona `https://` quando falta)
- Validação de URL (esquema HTTP/HTTPS e domínio válido)
- Redirecionamento pelo código curto com contagem de acessos
- Página de estatísticas por link
- Botão de copiar o link curto
- Página 404 para códigos inexistentes

## Stack

| Camada     | Tecnologia            |
|------------|-----------------------|
| Linguagem  | Ruby 3.2              |
| Framework  | Ruby on Rails 8.1     |
| Banco      | SQLite (dev/test)     |
| Front-end  | ERB + CSS (tema escuro) |
| Testes     | Minitest              |

## Modelo de dados

**Link**

| Campo          | Tipo    | Observação                                  |
|----------------|---------|---------------------------------------------|
| `original_url` | string  | Obrigatório, normalizado e validado         |
| `short_code`   | string  | Único, indexado; gerado via Base62 do `id`  |
| `clicks_count` | integer | Default `0`; incrementado atomicamente      |

## Rotas

| Rota             | Ação                                       |
|------------------|--------------------------------------------|
| `GET /`          | Formulário + links recentes                |
| `POST /links`    | Cria um link encurtado                      |
| `GET /links/:id` | Estatísticas do link                        |
| `GET /:code`     | Redireciona para a URL original e conta o clique |

## Como rodar localmente

Pré-requisitos: Ruby 3.2+ e Bundler.

```bash
# 1. Clone o repositório
git clone https://github.com/Dudainfinity/ShortLink.git
cd ShortLink

# 2. Instale as dependências
bundle install

# 3. Crie e migre o banco de dados
bin/rails db:prepare

# 4. Suba o servidor
bin/rails server
```

Acesse `http://localhost:3000`, cole uma URL e receba o código curto.

## Testes

```bash
bin/rails test
```

A suíte cobre a codificação Base62 (incluindo ida e volta), as validações e a
normalização de URL do modelo, e o fluxo de ponta a ponta (criar link, redirecionar,
contar clique e responder 404 para código inexistente).

## Decisões de implementação

- **Redirect 302, não 301** — um `301` é cacheado pelo navegador, que passaria a pular o
  servidor nas próximas visitas e o contador não registraria os acessos. O `302` garante
  que toda visita passe pela aplicação.
- **`update_counters` em vez de `increment!`** — `increment!` faz leitura-modificação-escrita
  em Ruby (sujeito a race condition); `update_counters` delega a soma ao banco em uma única
  instrução atômica.
- **Código derivado do `id`** — elimina a necessidade de gerar um código aleatório e
  consultar o banco em loop até achar um livre.

---

Desenvolvido por [Dudainfinity](https://github.com/Dudainfinity).
