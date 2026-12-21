# Mosaic Stock Keeper (ARA 3297) - tracks glass tesserae stock cover, reorder point and order size for a mosaic workshop
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:32970.
require "http/server"
require "json"

module Ara3297
  VERSION         = "0.1.0"
  PORT            = 32970
  NAME_EN         = "Mosaic Stock Keeper"
  NAME_PT         = "Mosaico · Controle de estoque"
  NAME_ES         = "Mosaico · Control de inventario"
  DEFAULTS        = [40.0, 6.0, 2.0, 1.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a finish/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    cover = b > 0 ? a / b : 0.0
    reorder = b * (c + d) * f
    order = (b * 4.0 - a + reorder).ceil
    order = 0.0 if order < 0
    [cover, reorder, order, reorder * 19.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3297"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#2dd4bf"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3297 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Mosaic Stock Keeper · ARA 3297</title><style>
:root{--acc:#2dd4bf;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#2dd4bf33,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:flex;flex-direction:column;gap:18px}header{border-radius:999px;padding:18px 28px}.stats{grid-template-columns:repeat(4,1fr)}@media(max-width:760px){.stats{grid-template-columns:repeat(2,1fr)}header{border-radius:28px}}
</style></head><body><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="tile"><rect x="20" y="20" width="36" height="36" fill="#2dd4bf"/><rect x="62" y="20" width="36" height="36" fill="#2dd4bf" opacity=".55"/><rect x="20" y="62" width="36" height="36" fill="#2dd4bf" opacity=".55"/><rect x="62" y="62" width="36" height="36" fill="#2dd4bf"/></svg></div><span class="pill">ARA 3297 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<section class="panel"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="40.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="6.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="2.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="1.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</div><footer>ARA 3297 · Mosaic · 127.0.0.1:32970</footer>
<script>
var I18N={"en": {"tag": "tracks glass tesserae stock cover, reorder point and order size for a mosaic workshop", "calc": "Calculate", "variant": "Finish / variant", "result": "Result", "notes": "Bench notes", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Mosaic Stock Keeper", "in0": "Current stock (kg)", "out0": "Weeks of cover", "in1": "Use per week", "out1": "Reorder point", "in2": "Supplier lead time (weeks)", "out2": "Suggested order (kg)", "in3": "Safety cover (weeks)", "out3": "Stock value at risk", "var0": "Fine", "var1": "Standard", "var2": "Heavy", "var3": "Rustic", "var4": "Precision", "note0": "Reorder when you hit the point, not when the shelf is empty.", "note1": "Lead time is the supplier's promise; safety cover is your insurance.", "note2": "Count stock on the same weekday; rhythm beats precision here.", "note3": "Slow stock ties up bench money: order smaller, more often."}, "pt": {"tag": "controla cobertura de estoque de tesselas de vidro, ponto de reposição e tamanho do pedido numa oficina de mosaico", "calc": "Calcular", "variant": "Acabamento / variante", "result": "Resultado", "notes": "Notas de bancada", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Mosaico · Controle de estoque", "in0": "Estoque atual (kg)", "out0": "Semanas de cobertura", "in1": "Uso por semana", "out1": "Ponto de reposição", "in2": "Prazo do fornecedor (semanas)", "out2": "Pedido sugerido (kg)", "in3": "Cobertura de segurança (semanas)", "out3": "Valor em risco", "var0": "Fino", "var1": "Padrão", "var2": "Pesado", "var3": "Rústico", "var4": "Precisão", "note0": "Reponha ao atingir o ponto, não quando a prateleira esvaziar.", "note1": "Prazo é a promessa do fornecedor; segurança é o seu seguro.", "note2": "Conte o estoque no mesmo dia da semana; ritmo vence precisão.", "note3": "Estoque parado prende dinheiro da bancada: peça menos, mais vezes."}, "es": {"tag": "controla la cobertura de inventario de teselas de vidrio, el punto de reorden y el tamaño del pedido en un taller de mosaico", "calc": "Calcular", "variant": "Acabado / variante", "result": "Resultado", "notes": "Notas de taller", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Mosaico · Control de inventario", "in0": "Inventario actual (kg)", "out0": "Semanas de cobertura", "in1": "Uso por semana", "out1": "Punto de reorden", "in2": "Plazo del proveedor (semanas)", "out2": "Pedido sugerido (kg)", "in3": "Cobertura de seguridad (semanas)", "out3": "Valor en riesgo", "var0": "Fino", "var1": "Estándar", "var2": "Pesado", "var3": "Rústico", "var4": "Precisión", "note0": "Reordena al llegar al punto, no con el estante vacío.", "note1": "El plazo es la promesa del proveedor; la seguridad, tu seguro.", "note2": "Cuenta el inventario el mismo día; el ritmo vence a la precisión.", "note3": "El inventario parado ata dinero: pide menos, más seguido."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var cover=b?a/b:0,re=b*(c+d)*f,ord=Math.max(Math.ceil(b*4-a+re),0);return[cover,re,ord,re*19.0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3297-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
var saved='en';try{saved=localStorage.getItem('ara3297-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3297","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3297 Mosaic Stock Keeper at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3297 #{VERSION}"
    else
      puts "usage: ara3297 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
