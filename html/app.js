// The page of a garage and of the impound lot. It only shows what the server sends and asks for changes.
const app = document.getElementById('app')
const S = { labels: {}, view: 'garage', data: null, busy: false }

function h(tag, props, ...kids) {
  const el = document.createElement(tag)
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null || v === false) continue
    if (k === 'class') el.className = v
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v)
    else if (k.includes('-') || k === 'style') el.setAttribute(k, v)
    else el[k] = v
  }
  for (const kid of kids.flat(Infinity)) if (kid !== null && kid !== undefined && kid !== false) el.append(kid)
  return el
}

const NS = 'http://www.w3.org/2000/svg'
const PATHS = { garage: 'M3 21V9l9-5 9 5v12M7 21v-8h10v8M7 17h10', close: 'M6 6l12 12M18 6L6 18' }
function icon(name) {
  const svg = document.createElementNS(NS, 'svg')
  svg.setAttribute('viewBox', '0 0 24 24')
  svg.setAttribute('aria-hidden', 'true')
  const path = document.createElementNS(NS, 'path')
  path.setAttribute('d', PATHS[name])
  svg.append(path)
  return svg
}

const list = (x) => (Array.isArray(x) ? x : []) // an empty Lua table can arrive as an object
const t = (key, ...args) => args.reduce((text, a) => text.replace('%s', () => a), S.labels[key] ?? key).replaceAll('%%', '%')
const money = (n) => '$' + Number(n || 0).toLocaleString('en-US')

async function post(name, data = {}) {
  try {
    const res = await fetch(`https://${GetParentResourceName()}/${name}`, { method: 'POST', body: JSON.stringify(data) })
    return (await res.json()) || { ok: false, err: 'err_generic' }
  } catch {
    return { ok: false, err: 'err_generic' }
  }
}

function toast(text) {
  app.querySelector('.toast')?.remove()
  const el = h('div', { class: 'toast', role: 'alert' }, text)
  app.append(el)
  setTimeout(() => el.remove(), 4500)
}

// One request at a time; afterwards the page is read again.
async function act(name, plate) {
  if (S.busy) return
  S.busy = true
  draw()
  const res = await post(name, { plate })
  if (!res.close) {
    const again = await post(S.view)
    if (again.ok) S.data = again
  }
  S.busy = false
  draw()
  if (!res.ok) toast(t(res.err || 'err_generic', ...list(res.args)))
}

const meter = (label, value) => h('div', { class: value < 25 ? 'meter low' : 'meter' }, `${label} ${value}%`, h('div', {}, h('i', { style: `width:${Math.max(0, Math.min(100, value))}%` })))

function card(c, note, text, name, main) {
  return h('div', { class: 'card' },
    h('div', { class: 'car' }, c.label, h('span', { class: 'plate' }, c.plate), note ? h('small', {}, note) : null,
      h('div', { class: 'meters' }, meter(t('ui_fuel'), c.fuel), meter(t('ui_condition'), c.health))),
    h('button', { class: main ? 'btn go' : 'btn', disabled: S.busy, onclick: () => act(name, c.plate) }, text))
}

const VIEWS = {
  garage(d) {
    const cars = list(d.cars)
    return [h('p', { class: 'help' }, `${t('ui_help')} ${t('ui_spaces', cars.length, d.max)}`),
      cars.length ? cars.map((c) => card(c, null, c.fee > 0 ? `${t('ui_take')} · ${money(c.fee)}` : t('ui_take'), 'take', true)) : h('p', { class: 'help' }, t('ui_empty'))]
  },
  impound(d) {
    const cars = list(d.cars)
    const outside = list(d.outside)
    return [h('p', { class: 'help' }, t('ui_impound_help')),
      cars.length ? cars.map((c) => card(c, t('reason_' + c.reason), c.fee > 0 ? `${t('ui_release')} · ${money(c.fee)}` : t('ui_release'), 'release', true)) : h('p', { class: 'help' }, t('ui_impound_empty')),
      outside.length ? [h('h2', {}, t('ui_outside')), h('p', { class: 'help' }, t('ui_outside_help', money(outside[0].fee))),
        outside.map((c) => card(c, null, t('ui_recover'), 'recover', false))] : null]
  },
}

function draw() {
  if (!S.data) return
  const close = t('ui_close')
  const scroll = app.querySelector('.view')?.scrollTop || 0
  app.replaceChildren(
    h('div', { class: 'head' }, h('div', { class: 'logo' }, icon('garage')), h('div', { class: 'name' }, h('h1', {}, S.data.label), h('small', {}, t('blip_' + S.view))),
      h('button', { class: 'x', title: close, 'aria-label': close, onclick: () => post('close') }, icon('close'))),
    h('div', { class: 'view' }, VIEWS[S.view](S.data)))
  app.querySelector('.view').scrollTop = scroll
}

window.addEventListener('message', ({ data }) => {
  if (data.action === 'close') app.hidden = true
  if (data.action === 'open') {
    Object.assign(S, { labels: data.labels, view: data.view, data: data.data, busy: false })
    draw()
    app.querySelector('.view').scrollTop = 0
    app.hidden = false
  }
})
window.addEventListener('keydown', (e) => { if (e.key === 'Escape' && !app.hidden) post('close') })
