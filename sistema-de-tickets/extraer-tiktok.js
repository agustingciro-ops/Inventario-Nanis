// Se ejecuta en una pestaña de TikTok Seller Center (seller-us.tiktok.com) con la sesión iniciada.
// Devuelve el catálogo compacto como texto JSON para sincronizar.html.
// IMPORTANTE: esta es la ÚNICA copia del código. La tarea diaria la descarga de GitHub Pages;
// no se debe pegar una copia del código en otro lado (así fue como se perdieron las tallas).
// Si TikTok no entrega todas las tallas de un producto, el script se detiene con error
// y no se sincroniza nada: es mejor no actualizar que guardar el inventario incompleto.
(async () => {
  const H = { headers: { 'X-Tt-Oec-Region': 'US' } };
  const pedir = async (url, intentos = 3) => {
    for (let n = 1; ; n++) {
      try {
        const j = await (await fetch(url, H)).json();
        if (j.code === 0) return j;
        if (n >= intentos) throw new Error('TikTok respondió: ' + j.message);
      } catch (e) { if (n >= intentos) throw e; }
      await new Promise(r => setTimeout(r, 1500 * n));
    }
  };
  const BASE = '/api/v1/product/local/products/list?locale=en&language=en&aid=4068&app_name=i18n_ecom_shop&device_platform=web&profile=1&tab_id=1&page_size=100&sku_number=500&is_need_target_stock=true&same_product_page_size=3&product_sort_fields=3&product_sort_types=0&page_number=';
  let all = [], page = 1, total = 1;
  while (all.length < total && page < 20) {
    const j = await pedir(BASE + page);
    total = j.data.total_product_count; all = all.concat(j.data.products || []); page++;
    if (!(j.data.products || []).length) break;
  }
  if (all.length < total) throw new Error(`TikTok entregó ${all.length} de ${total} productos`);
  // La lista de productos trae solo 1 SKU (1 talla) por producto: todas las tallas/colores se piden aparte
  const SKUS = '/api/v1/product/local/product/skus/list?locale=en&language=en&aid=4068&app_name=i18n_ecom_shop&device_platform=web&tab_id=2&is_online_version=true&need_dt_warehouse=false&sku_fetch_condition=2&is_need_target_stock=true&product_id=';
  const faltan = all.filter(p => (p.skus || []).length < (p.total_sku_count || 0));
  let k = 0;
  await Promise.all(Array.from({ length: 4 }, async () => {
    while (k < faltan.length) {
      const p = faltan[k++];
      const j = await pedir(SKUS + p.product_id + '&oec_seller_id=' + p.seller_id + '&seller_id=' + p.seller_id);
      const s = Array.isArray(j.data) ? j.data : (j.data?.skus || []);
      if (s.length) p.skus = s;
    }
  }));
  // Productos que no van en el buscador (ni fotos ni inventario)
  const EXCLUIR = /mystery\s*box|surprise\s*combos?/i;
  const isShoe = p => (p.categories || []).some(c => /shoe|footwear|sandal|sneaker|flat|espadrille|heel|wedge|trainer/i.test(c.name));
  const tipoDe = p => (p.categories || []).some(c => /sneaker|trainer|walking/i.test(c.name)) ? 'Tenis' : 'Sandalia';
  const alturaDe = t => { const m = String(t).match(/(\d+(?:[.,]\d+)?)\s*cm/i); if (m) return m[1].replace(',', '.') + ' cm'; return /\bflats?\b/i.test(t) ? 'Flat' : ''; };
  const modeloDe = t => {
    let s = String(t).split(/\s\/|\/|\s[-–]|[-–]\s|:|,/)[0].trim().replace(/\s+/g, ' ');
    s = s.replace(/[-\s]*colombian.*$/i, '').trim() || s;
    if (s.split(' ').length > 3) s = s.split(' ')[0];
    return s.toLowerCase().replace(/(^|\s)\S/g, x => x.toUpperCase());
  };
  const out = [], incompletos = [];
  let esperados = 0;
  for (const p of all) {
    if (p.product_status_view?.product_main_status !== 1 || !isShoe(p) || EXCLUIR.test(p.product_name)) continue;
    esperados += p.total_sku_count || (p.skus || []).length;
    if ((p.skus || []).length < (p.total_sku_count || 0)) incompletos.push(`${p.product_name.slice(0, 40)} (${(p.skus || []).length}/${p.total_sku_count})`);
    const props = p.sale_properties || [];
    // La variante de foto suele llamarse Color, pero algunos productos usan otro nombre (p. ej. Katrinas: Animado / No animado)
    const colorProp = props.find(x => /color/i.test(x.name)) || props.find(x => !/talla|size|altura|height/i.test(x.name));
    const seen = {};
    const colors = colorProp ? colorProp.values.map(v => { let n = v.name.trim() || 'Único'; seen[n] = (seen[n] || 0) + 1; if (seen[n] > 1) n += ' ' + seen[n]; return [n, (v.image?.uri || p.image?.uri || ''), String(v.id)]; }) : [['Único', (p.image?.uri || ''), '']];
    const cIdx = Object.fromEntries(colors.map((c, i) => [c[2], i]));
    const altP = alturaDe(p.product_name);
    const skus = (p.skus || []).map(s => {
      const g = re => (s.properties || []).find(x => re.test(x.name))?.value_name?.trim() || '';
      // Stock físico en la bodega de Davenport (= columna "Total in-stock quantity in Shop location Davenport" del Excel), no "Available quantity"
      const stock = (s.quantities || []).filter(q => /davenport/i.test(q.warehouse?.name || '')).reduce((a, q) => a + (q.total_quantity || 0), 0);
      const alt = g(/altura|height/i);
      const cv = colorProp && (s.properties || []).find(x => x.name === colorProp.name);
      return [s.id, colorProp && cv ? (cIdx[String(cv.value_id)] ?? 0) : 0, g(/talla|size/i), alt ? alturaDe(alt) || alt : altP, stock];
    });
    out.push([p.product_id, modeloDe(p.product_name), p.product_name.slice(0, 90), tipoDe(p), altP, colors.map(c => [c[0], c[1]]), skus]);
  }
  if (incompletos.length) throw new Error(`TikTok no entregó todas las tallas de ${incompletos.length} productos: ` + incompletos.slice(0, 5).join('; '));
  return JSON.stringify({ v: 2, fecha: new Date().toISOString(), esperados, p: out });
})();
