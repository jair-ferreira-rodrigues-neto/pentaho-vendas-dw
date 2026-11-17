# Dashboard interativo no CDE

O dashboard `Painel de Vendas (CDE)` foi montado no Community Dashboard Editor do Pentaho Server 9.4 e salvo em `/public/Vendas`. Os plugins `pentaho-cdf`, `cda` e `pentaho-cdf-dd` já vêm na pasta `pentaho-solutions/system` do servidor usado; o que estava fora do ar era só a página do Marketplace.

A interatividade vem de dois filtros (ano e continente), de uma faixa de KPIs e de quatro gráficos que se atualizam juntos. Clicar numa fatia da pizza de continentes muda o filtro de continente.

## Layout

| Linha | Colunas (Column Span em Medium Devices) |
| --- | --- |
| `titulo` | `titulo_txt` com um título em HTML |
| `linha_filtros` | `filtro_ano` (6), `filtro_cont` (6) |
| `linha_kpis` | `kpi_receita`, `kpi_margem`, `kpi_margem_pct`, `kpi_pedidos` (3 cada) |
| `linha_graf1` | `graf_mes` (6), `graf_tipo` (6) |
| `linha_graf2` | `graf_continente` (6), `graf_top` (6) |
| `aux` | usada só como Html Object do componente dos KPIs |

## Datasources

Todos são `sql over sqlJndi`, com o nome JNDI `dw_vendas` (a conexão criada em Manage Data Sources). O SQL está em `sql/consultas_dashboard.sql`, na ordem abaixo.

| Datasource | Parâmetros | Output Columns |
| --- | --- | --- |
| `q_anos` | nenhum | todas |
| `q_conts` | nenhum | todas |
| `q_kpi` | `p_ano`, `p_cont` | todas |
| `q_mes` | `p_ano`, `p_cont` | todas |
| `q_tipo` | `p_ano`, `p_cont` | `[0,1]` |
| `q_continente` | `p_ano` | todas |
| `q_top` | `p_ano`, `p_cont` | `[0,2]` |

Parâmetros dos datasources: `p_ano` do tipo Numeric, com valor padrão `-1` (que significa "Todos"), e `p_cont` do tipo String, com valor padrão `Todos`.

## Componentes

| Nome | Tipo | Configuração principal |
| --- | --- | --- |
| `p_ano` | Simple Parameter | valor `-1` |
| `p_cont` | Simple Parameter | valor `Todos` |
| `sel_ano` | Select Component | Parameter `p_ano`, Datasource `q_anos`, Html Object `filtro_ano` |
| `sel_cont` | Select Component | Parameter `p_cont`, Datasource `q_conts`, Html Object `filtro_cont` |
| `kpis_txt` | Text Component | Listeners `p_ano` e `p_cont`, Html Object `aux`, Expression abaixo |
| `ch_mes` | CCC Line Chart | `q_mes`, `graf_mes`, Parameters e Listeners `p_ano` e `p_cont` |
| `ch_tipo` | CCC Bar Chart | `q_tipo`, `graf_tipo`, Parameters e Listeners `p_ano` e `p_cont` |
| `ch_continente` | CCC Pie Chart | `q_continente`, `graf_continente`, Parameters e Listeners só `p_ano`, `clickable` ligado |
| `ch_top` | CCC Bar Chart | `q_top`, `graf_top`, Parameters e Listeners `p_ano` e `p_cont` |

Nos gráficos, Parameters tem a forma `[["p_ano","p_ano"],["p_cont","p_cont"]]`.

### Expression do `kpis_txt`

```javascript
function() {
  var d = this.dashboard || Dashboards;
  var ano = d.getParameterValue('p_ano');
  var cont = d.getParameterValue('p_cont');
  var f = function(v, n) {
    return Number(v).toLocaleString('pt-BR', {minimumFractionDigits: n, maximumFractionDigits: n});
  };
  var cx = function(rotulo, valor) {
    return '<div style="font-size:13px">' + rotulo + '</div><div style="font-size:26px;font-weight:bold">' + valor + '</div>';
  };
  $.getJSON('/pentaho/plugin/cda/api/doQuery', {
    path: '/public/Vendas/painel_vendas_cde.cda',
    dataAccessId: 'q_kpi',
    paramp_ano: ano,
    paramp_cont: cont
  }, function(data) {
    var r = data.resultset[0];
    if (!r) return;
    $('#kpi_receita').html(cx('Receita', f(r[0], 2)));
    $('#kpi_margem').html(cx('Margem', f(r[1], 2)));
    $('#kpi_margem_pct').html(cx('Margem %', f(r[2], 1)));
    $('#kpi_pedidos').html(cx('Pedidos', f(r[3], 0)));
  });
  return '';
}
```

### `clickAction` do `ch_continente`

```javascript
function(scene) {
  var cat = (scene.atoms && scene.atoms.category) ? scene.atoms.category.value : scene.getCategory();
  var d = (typeof dashboard !== 'undefined') ? dashboard : (this.dashboard || window.dashboard);
  d.fireChange('p_cont', cat);
}
```

## Valores conferidos

| Seleção | Receita | Margem | Pedidos |
| --- | --- | --- | --- |
| Todos, Todos | 15.226.080,56 | 11.365.235,66 | 25.164 |
| 2021, Todos | 5.982.860,68 | 4.470.653,78 | 10.695 |
| Todos, América do Norte | 9.297.987,22 | 6.943.287,72 | 15.704 |
| Clique em Ásia | 2.928.697,88 | 2.184.289,08 | 5.696 |
| Clique em Europa | 2.838.032,47 | 2.116.553,57 | 5.397 |

## Problemas encontrados

| Problema | Solução |
| --- | --- |
| `SyntaxError: function statement requires a name` e página em branco | Remover o componente Function sem nome e calcular os KPIs no Expression do Text Component |
| Receita sumia dos KPIs | O Html Object do Text Component limpava a coluna `kpi_receita`; passou para a linha `aux` |
| `ReferenceError: Dashboards is not defined` ao clicar | Usar a variável `dashboard` no `clickAction` |
| Gráficos com séries a mais | Output Columns `[0,1]` em `q_tipo` e `[0,2]` em `q_top` |
| Mensagem "This prompt is mandatory" ao voltar para Todos | O código `0` de "Todos" era lido como vazio; passou a ser `-1` |
