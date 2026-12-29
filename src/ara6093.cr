# Walking & Cycling Mobility Chronicler (ARA 6093) - Diary of urban rides and walks
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:60930.
# Educational only: does not replace a qualified professional or emergency services; no personalized health or safety recommendation; neighbor and home data never leave this device.
require "http/server"
require "json"

module Ara6093
  VERSION         = "0.1.0"
  PORT            = 60930
  NAME_EN         = "Walking & Cycling Mobility Chronicler"
  NAME_PT         = "Cronista de Mobilidade a Pé e de Bicicleta"
  NAME_ES         = "Cronista de Movilidad a Pie y en Bicicleta"
  DEFAULTS        = [120.0, 47.0, 4.0, 16.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure core. a = planned total, b = already done, c = pace per period,
  # d = periods left, variant = pace factor index (0..4).
  # Returns [remaining, needed per period, projected total, progress %].
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    remaining = [a - b, 0.0].max
    projected = b + c * f * d
    projected = [projected, a].min if a > 0
    [remaining, d > 0 ? remaining / d : 0.0, projected, a > 0 ? b / a * 100.0 : 0.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara6093"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the projected total across the 5 paces.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[2] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#fbbf24"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 6093 - projected total by pace</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Walking & Cycling Mobility Chronicler · ARA 6093</title><style>
:root{--acc:#fbbf24;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#fbbf2433,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{max-width:860px}.panel,.hero,.notes{margin-top:18px;background:repeating-linear-gradient(transparent 0 31px,rgba(255,255,255,.06) 31px 32px),var(--card)}.stats{grid-template-columns:repeat(2,1fr)}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="Walking & Cycling Mobility Chronicler motif"><rect x="30" y="14" width="64" height="92" rx="10" fill="none" stroke="#fbbf24" stroke-width="5"/><path d="M44 14 v92 M56 38 h26 M56 56 h26 M56 74 h18" stroke="#fbbf24" stroke-width="5" stroke-linecap="round"/><circle cx="37" cy="32" r="3.5" fill="#fbbf24"/><circle cx="37" cy="60" r="3.5" fill="#fbbf24"/><circle cx="37" cy="88" r="3.5" fill="#fbbf24"/></svg></div><span class="pill">ARA 6093 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool" style="display:contents"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="120.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="47.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="4.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="16.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>

<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><strong data-i18n="limits"></strong></p><p><button type="button" id="expbtn" data-i18n="exp"></button> <label style="display:inline-block"><span data-i18n="imp"></span> <input type="file" id="impfile" accept="application/json" style="width:auto"></label></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 6093 · Walking & Cycling Mobility Chronicler · 127.0.0.1:60930</footer>
<script>
var I18N={"en": {"tag": "Diary of urban rides and walks", "name": "Walking & Cycling Mobility Chronicler", "limits": "Educational, local-first tool: no accounts, no tracking, nothing leaves this device; no data about neighbors or your home is sent anywhere. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. Health and emergencies are educational only: in an emergency, call the emergency services.", "local": "Local-first · no account · neighbor and home data never leave this device", "a11y": "This page is an example: measured accent contrast 11.5:1 on the background, full keyboard navigation, visible focus, alt text and reduced-motion support.", "calc": "Calculate", "variant": "Pace / variant", "result": "Result", "notes": "City notes", "exp": "Export my data (JSON)", "imp": "Import data (JSON)", "skip": "Skip to the tool", "api": "API on this port", "in0": "Rides and walks to log this season", "out0": "Still to log", "note0": "Log the ride the same evening: distance fades, but the heron by the canal and the new mural stay if you write them down.", "in1": "Already logged", "out1": "Needed per week", "note1": "A diary of small trips beats a yearly total: three blocks to the market, twice a week, is a city habit forming.", "in2": "Logged per week", "out2": "Projected logged", "note2": "Note the weather honestly: the rainy entries are the ones that later prove your routine survives winter.", "in3": "Weeks left in the season", "out3": "Progress so far (%)", "note3": "Everything stays on this device: export a local JSON backup you control; your diary never leaves this machine.", "var0": "Gentle pace", "var1": "Base pace", "var2": "Focused pace", "var3": "Intensive pace", "var4": "Light week pace"}, "pt": {"tag": "Diário de pedaladas e caminhadas urbanas", "name": "Cronista de Mobilidade a Pé e de Bicicleta", "limits": "Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho e nenhum dado de vizinhos ou da sua casa é enviado a lugar nenhum. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Saúde e emergência são só educativos: em emergência, ligue para os serviços de emergência.", "local": "Local e privado · sem conta · dados de vizinhos e da casa nunca saem deste aparelho", "a11y": "Esta página é exemplo: contraste medido do destaque de 11.5:1 sobre o fundo, navegação completa por teclado, foco visível, textos alternativos e suporte a movimento reduzido.", "calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas da cidade", "exp": "Exportar meus dados (JSON)", "imp": "Importar dados (JSON)", "skip": "Pular para a ferramenta", "api": "API nesta porta", "in0": "Pedaladas e caminhadas a registrar na estação", "out0": "Falta registrar", "note0": "Registre a pedalada na mesma noite: a distância some, mas a garça no canal e o mural novo ficam se você escrever.", "in1": "Já registradas", "out1": "Necessário por semana", "note1": "Um diário de trajetos pequenos vence um total anual: três quadras até o mercado, duas vezes por semana, é hábito de cidade nascendo.", "in2": "Registradas por semana", "out2": "Projeção de registradas", "note2": "Anote o tempo com honestidade: são os registros de chuva que depois provam que sua rotina sobrevive ao inverno.", "in3": "Semanas restantes da estação", "out3": "Progresso até aqui (%)", "note3": "Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; seu diário nunca sai desta máquina.", "var0": "Ritmo gentil", "var1": "Ritmo base", "var2": "Ritmo focado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana leve"}, "es": {"tag": "Diario de pedaleadas y caminatas urbanas", "name": "Cronista de Movilidad a Pie y en Bicicleta", "limits": "Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo y ningún dato de vecinos o de tu casa se envía a ningún lugar. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. Salud y emergencia son solo educativos: en una emergencia, llama a los servicios de emergencia.", "local": "Local y privado · sin cuenta · los datos de vecinos y de la casa nunca salen de este dispositivo", "a11y": "Esta página es un ejemplo: contraste medido del acento de 11.5:1 sobre el fondo, navegación completa por teclado, foco visible, textos alternativos y soporte de movimiento reducido.", "calc": "Calcular", "variant": "Ritmo / variante", "result": "Resultado", "notes": "Notas de la ciudad", "exp": "Exportar mis datos (JSON)", "imp": "Importar datos (JSON)", "skip": "Saltar a la herramienta", "api": "API en este puerto", "in0": "Pedaleadas y caminatas por registrar esta temporada", "out0": "Falta registrar", "note0": "Registra la pedaleada la misma noche: la distancia se olvida, pero la garza en el canal y el mural nuevo quedan si los escribes.", "in1": "Ya registradas", "out1": "Necesario por semana", "note1": "Un diario de trayectos pequeños vence a un total anual: tres cuadras al mercado, dos veces por semana, es un hábito de ciudad naciendo.", "in2": "Registradas por semana", "out2": "Proyección de registradas", "note2": "Anota el clima con honestidad: los registros de lluvia son los que luego prueban que tu rutina sobrevive al invierno.", "in3": "Semanas restantes de la temporada", "out3": "Progreso hasta aquí (%)", "note3": "Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; tu diario nunca sale de esta máquina.", "var0": "Ritmo amable", "var1": "Ritmo base", "var2": "Ritmo enfocado", "var3": "Ritmo intensivo", "var4": "Ritmo de semana ligera"}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){var rem=Math.max(a-b,0);return [rem,d>0?rem/d:0,a>0?Math.min(a,b+c*f*d):b+c*f*d,a>0?b/a*100:0];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara6093-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});
if(window.onLang)window.onLang(l);}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
document.getElementById('expbtn').addEventListener('click',function(){
var data={agent:'ara6093',lang:document.documentElement.lang,variant:document.getElementById('variant').value,
inputs:[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;})};
var a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(data,null,2)],{type:'application/json'}));
a.download='ara6093-data.json';a.click();URL.revokeObjectURL(a.href);});
document.getElementById('impfile').addEventListener('change',function(ev){
var file=ev.target.files[0];if(!file)return;var rd=new FileReader();
rd.onload=function(){try{var data=JSON.parse(rd.result);
if(data.inputs)data.inputs.forEach(function(v,j){document.getElementById('in'+j).value=v;});
if(data.variant!==undefined)document.getElementById('variant').value=data.variant;
if(data.lang)setLang(data.lang.slice(0,2));run();}catch(e){}};
rd.readAsText(file);});

var saved='en';try{saved=localStorage.getItem('ara6093-lang')||'en';}catch(e){}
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
        ctx.response.print %({"ok":true,"agent":"ara6093","port":#{PORT}})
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
        if ["/", "/api/health", "/api/demo", "/api/calculate"].includes?(ctx.request.path)
          ctx.response.status_code = 405
          ctx.response.content_type = "application/json"
          ctx.response.print %({"error":"method not allowed"})
        else
          ctx.response.status_code = 404
          ctx.response.print "not found"
        end
      end
    end
    puts "ARA 6093 #{NAME_EN} at http://127.0.0.1:#{PORT}"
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
      puts "ara6093 #{VERSION}"
    else
      puts "usage: ara6093 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
