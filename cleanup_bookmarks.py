import json, os, sys, copy, uuid, shutil
sys.stdout.reconfigure(encoding='utf-8')

home = os.environ.get('USERPROFILE', '')
chrome_path = os.path.join(home, 'AppData', 'Local', 'Google', 'Chrome', 'User Data', 'Default', 'Bookmarks')
brave_path = os.path.join(home, 'AppData', 'Local', 'BraveSoftware', 'Brave-Browser', 'User Data', 'Default', 'Bookmarks')
chrome_backup = chrome_path + '.backup'
brave_backup = brave_path + '.backup'

# Restore from backups
shutil.copy2(chrome_backup, chrome_path)
shutil.copy2(brave_backup, brave_path)

# ============================================================
# DEAD URLS
# ============================================================
DEAD_DOMAINS = {
    # DNS failures / domains gone
    '1video1.ru', 'aeroflotbonus.ru', 'anidub.com', 'baskino.com',
    'boracayinfo.net', 'cj3z.com', 'defiant-music.net.ru', 'dileomit.ru',
    'elcolibri.net', 'empiretv.org', 'edem.tv', 'forum.rsload.net',
    'forum.sibsection.com', 'forum.worldofwarcraft.ru', 'gidonline.ru',
    'grooveshark.com', 'holding-unistroy.ru', 'indiagoa.ru',
    'kazan.irr.ru', 'ladya-kazan.ru', 'lightroom.ru', 'moimod.ru',
    'muzbox.org', 'mywildvacation.com', 'myzuka.ru', 'wowdata.ru',
    'news.insearchofchicas.org', 'novafilm.tv', 'pro100shara.org.ua',
    'rcrugroup.ru', 'russia.triviador.com', 'rustrackers.ru',
    'showsbox.ru', 'tat-magellan.ru', 'the-cinema.club', 'volkova22.ru',
    'wiki.klerk.ru', 'wow-professions.net', 'wowedge.info',
    'audiofight.info', 'don-kagjust.ru', 'wowreforge.com',
    'wow-europe.com', 'eu.wowarmory.com', 'wowraider.ru',
    'wowopedia.blogspot.com', 'kaermorhenguild.mybb.ru',
    'msilab.net', 'insearchofchicas.org',
    'forums.wow-europe.com', 'wow.blizzard-rus.ru', 'wow.curse.com',
    'askmrrobot.com', 'pb.wtf', 'g2.botva.ru',
    'heroeswm.ru', 'gladiators.ru', 'pwonline.ru',
    'money.yandex.ru', 'azubu.tv', 'tnt-tv.ru',
    'mekc.info', 'odnovremenno.com', 'miranda-planet.com',
    'clickandpay.ru', 'cityvape.ru', 'ecigtalk.ru', 'heavengifts.com',
    'allbesta.net', 'xmao.megafon.ru', 'uralinfo.megafon.ru',
    'dostavka.ru', 'yuganforum.ru', 'nagradazatrud.ru',
    'kazanflorist.ru', 'tfile.ru',
    'californian-bi4.livejournal.com', 'puerrtto.livejournal.com',
    'prophotos-ru.livejournal.com', 'pxel.ru', 'copiamos.ru',
    'hotelnewgarden.com', 'hotelcasavaleria.com',
    'icstrvl.ru', 'kenilworthhotels.com', 'alilahotels.com',
    'whatsupgoa.com', 'maharaja-house.ru', 'ogoa.ru',
    'forum.travellanka.ru', 'event.lk',
    'astoriaboracay.com', 'myboracayguide.com', 'boracayweatherstation.com',
    'indivibe.com', 'rateq.com', 'mega555net9.com', 'ottclub.cc',
    'kazan21.ru', 'domvsad.ru', 'ulmart.ru', 'klerk.ru',
    'pingtest.net', 'alta.ru', 'fit4life.ru', 'goroskop2.com',
    'romanblagov.ru', 'onfoto.ru', 'lol-game.ru', 'kinopod.ru',
    'hdserials.ru', 'citydom.ru', 'qatarairways.com',
    'aziaiya.com', 'tophotels.ru',
    # New from re-check
    'lolking.net',  # shut down 2018
    'oneworldrtw.innosked.com',  # dead
    'murmolka.com',  # dead
    'elnidoviewdeck.com',  # dead hotel 404
    'sleepyti.me',  # dead
    'projektorshow.ucoz.ru',  # dead 404
    'livejournal.ru',  # old LJ redirect
    'rateq.com',  # dead currency converter
    'makeup-review.com.ua',  # dead (520)
    'afisha.ru',  # old domain
    'samokatus.ru',  # dead
    'ru.rateq.com',  # dead currency converter
    'kzn.citydom.ru',  # old Дом.ru
}

DEAD_URLS_PARTIAL = [
    'pegast.ru/hotels/', 'ebay.com/itm/', 'videozona.ru/photo_tests/',
    'spartakovskaya.ru/', 'happy-dom.ru/news/', 'impalatravel.com/',
    'bravoavia.ru/', 'vamana.ru/', 'blagoda.com/video/',
    'prostitutka-ket.livejournal.com', 'sharemyplaylists.com/',
    'kino-v-online.ru/', 'htc-online.ru/', 'notebook.ru/notebook/',
    'major-lexus.ru/', 'orbit-games.com/', 'pay.mts.ru/webportal/',
    'alfaportal.ru/', 'dialogs.yandex.ru/store/',
    'bowers-wilkins.ru/Society_of_Sound/', 'quto.ru/',
    'mercedes-benz.ru/content/russia/', 'audi.ru/ru/brand/',
    'nissan.ru/#vehicles/', 'volkswagen.ru/ru/models/',
    'travellanka.ru/', 'forum.awd.ru/',
    'booking.com/hotel/', 'agoda.ru/', 'agoda.com/',
    'tripadvisor.ru/Hotel_Review', 'tripadvisor.com/Hotel_Review',
    'docs.google.com/spreadsheets/d/1y1zE5Q2b',
    'docs.google.com/spreadsheets/d/1EpsWgyq',
    'adobe.com/ru/products/photoshopfamily',
    'mgstr.ru/', 'bodymaster.ru/', 'jaybirdsport.com/',
    'plati.ru/', 'mail.rambler.ru/', 'e.mail.ru/',
    'spbtv.com/', 'gismeteo.ru/city/daily/3993',
    'lka.ural.mts.ru/', 'ucabinet.u-tel.ru/',
    'uslugi.tatar.ru/', 'hmao.arbitr.ru/', 'my.arbitr.ru/',
    'regionz.ru/', 'admugansk.ru/', 'z95.ru/',
    'ixbt.com/digimage/', 'tech.onliner.by/2013/',
    '100500miles.ru/', 'esputnik.com/blog/',
    'sberbank-cib.ru/', 'w.qiwi.com/', 'arbitr.ru/vas/calc395/',
    'e-kazan.ru/citizens/', 'designzoom.ru/2012/',
    'my.ebay.com/', 'ticket.rzd.ru/',
    'xn--16-6kcanlcvri9axekmi8o',  # vape punycode
    'habrahabr.ru/sandbox/',  # old sandbox, not regular posts
]

REMOVE_EXACT = {
    'chrome://bookmarks/',
    'chrome-extension://eemcgdkfndhakfknompkggombfjjjeno/main.html#1',
    'chrome-native://newtab/',
}

def get_domain(url):
    try:
        from urllib.parse import urlparse
        return urlparse(url).hostname or ''
    except:
        return ''

def is_dead(url):
    if url in REMOVE_EXACT:
        return True
    domain = get_domain(url)
    bare = domain.removeprefix('www.') if domain else ''
    if domain in DEAD_DOMAINS or bare in DEAD_DOMAINS or ('www.' + bare) in DEAD_DOMAINS:
        return True
    for part in DEAD_URLS_PARTIAL:
        if part in url:
            return True
    return False

# ============================================================
# CATEGORIZATION - 13 folders
# ============================================================

def categorize(name, url):
    domain = get_domain(url)
    low = url.lower()
    ln = name.lower()

    # --- Existing folders (keep) ---
    if domain in ('www.bybit.com', 'safelychange.ru', 'www.bestchange.ru',
                   'smsfast.guru', 'cryptomus.com', 'sova.gg'):
        return 'Крипта'
    if 'safelychange' in low:
        return 'Крипта'

    if domain in ('gemini.google.com', 'claude.ai', 'grok.com', 'chatgpt.com',
                   'chat.deepseek.com', 'notebooklm.google.com', 'aistudio.google.com'):
        return 'AI'
    if 'bing.com/images/create' in low:
        return 'AI'

    if domain in ('garmoth.com', 'bdolytics.com'):
        return 'BDO'
    if 'playblackdesert.com' in low or 'black desert' in ln or 'black-desert' in low:
        return 'BDO'

    # --- Игры ---
    if domain in ('app.destinyitemmanager.com', 'warframe.market',
                   'ru.twitch.tv', 'www.twitch.tv', 'www.paladinsdecks.com',
                   'www.strategium.ru', 'eu.battle.net', 'ru.wowhead.com',
                   'arreat.ru', 'forums.goha.ru'):
        return 'Игры'
    if 'grow_castle' in low:
        return 'Игры'

    # --- Кино и Музыка (merged) ---
    if domain in ('www.youtube.com', 'filmix.co', 'megogo.ru', 'soap4.me',
                   'www.kinopoisk.ru', 'ororo.tv', 'pikabu.ru', 'www.adme.ru',
                   'www.1csc.ru'):
        return 'Кино и Музыка'
    if 'soap4youand.me' in low:
        return 'Кино и Музыка'
    if domain in ('music.yandex.ru', 'soundcloud.com', 'www.spotify.com',
                   'www.pandora.com', 'www.tidal.com', 'soundiiz.com'):
        return 'Кино и Музыка'
    if 'plati.market' in low and 'tidal' in ln:
        return 'Кино и Музыка'

    # --- Торрент ---
    if domain in ('rutracker.org', 'booktracker.org'):
        return 'Торрент'

    # --- Финансы ---
    if domain in ('alenka.capital', 'road2riches.ru', 'roundabout.ru',
                   'mfd.ru', 'forum.mfd.ru', 'smart-lab.ru',
                   'www.conomy.ru', 'www.e-disclosure.ru',
                   'blackterminal.ru', 'intelinvest.ru',
                   'longterminvestments.ru', 'financemarker.ru',
                   'alfabank.ru', 'rts.micex.ru',
                   'www.paypal.com', 'www.webmoney.ru'):
        return 'Финансы'
    if 'invest' in ln or 'инвестиц' in ln:
        return 'Финансы'
    if 'brokerzzs' in low:
        return 'Финансы'

    # --- Покупки ---
    if domain in ('www.avito.ru', 'letyshops.ru', 'plati.market',
                   'www.asos.com', 'v32.skladchik.org',
                   'sharewood.pro', 'sharewood.biz',
                   'www.fragrantica.ru', 'www.zagg.com'):
        return 'Покупки'
    if 'avito.ru' in low:
        return 'Покупки'

    # --- Учёба ---
    if domain in ('www.duolingo.com', 'arzamas.academy', 'app.grammarly.com',
                   'ru.khanacademy.org', 'ru.coursera.org', 'www.coursera.org',
                   'www.intuit.ru', 'universarium.org', 'www.lektorium.tv',
                   'www.twirpx.com', 'www.spreeder.com', '4brain.ru',
                   'www.englishuk.com', 'tvkultura.ru', 'eksmo.ru',
                   'tvoytrener.com', 'lingualeo.ru'):
        return 'Учёба'

    # --- Путешествия ---
    if domain in ('www.airbnb.ru', 'www.rome2rio.com', 'www.expedia.com',
                   'www.travel.ru', 'azuon.com', 'www.airlines-inform.ru',
                   'www.momondo.ru', 'nomadlist.com', 'www.s7.ru',
                   'booking.uvtaero.ru', 'm.level.travel',
                   'www.kayak.com', 'www.alamo.com', 'www.mfaic.gov.kh'):
        return 'Путешествия'

    # --- Сервисы (Google + Инструменты merged) ---
    if domain in ('mail.google.com', 'calendar.google.com',
                   'myactivity.google.com'):
        return 'Сервисы'
    if 'google.com/maps/timeline' in low:
        return 'Сервисы'
    if domain in ('www.google.ru', 'www.google.com'):
        if 'search' in low or 'webhp' in low or '/amp/' in low:
            return '_DEAD_'
        if 'accounts/ServiceLogin' in url:
            return '_DEAD_'  # old Gmail login URL, dupe
        return 'Сервисы'
    if domain in ('smallpdf.com', 'acrobat.adobe.com', 'www.speedtest.net',
                   'www.ati.su', 'www.amalgama-lab.com', 'tattoo-katalog.ru'):
        return 'Сервисы'

    # --- Дом и Сеть ---
    if domain and (domain.startswith('192.168.') or domain.startswith('217.151.')):
        return 'Дом и Сеть'
    if domain in ('kazan-tr.gazprom.ru',):
        return 'Дом и Сеть'
    if any(k in ln for k in ('adguard', 'asustornas', 'rumiwifi', 'mikrotik')):
        return 'Дом и Сеть'
    if 'mikrotik' in low:
        return 'Дом и Сеть'
    if 'habrahabr.ru' in low or 'habr.com' in low:
        if 'mikrotik' in ln:
            return 'Дом и Сеть'
        if 'spotify' in ln:
            return 'Кино и Музыка'
        return 'Учёба'
    if 'avgservis.ru' in low:
        return 'Дом и Сеть'
    if domain in ('www.3dnews.ru',) and 'mikrotik' in ln:
        return 'Дом и Сеть'
    if domain in ('www.technotrade.com.ua',) and 'mikrotik' in ln.lower():
        return 'Дом и Сеть'
    if domain in ('sanotes.ru',) and 'mikrotik' in ln:
        return 'Дом и Сеть'
    if domain in ('www.lan23.ru',) and ('mikrotik' in ln or 'routeros' in ln):
        return 'Дом и Сеть'

    # --- Личное (Соцсети + Личное + Фото + Разное merged) ---
    if domain in ('ru.pinterest.com', 'www.pinterest.com',
                   'www.linkedin.com', 'www.facebook.com',
                   'vkontakte.ru', 'vk.com',
                   'sergeydolya.livejournal.com'):
        return 'Личное'
    if domain in ('kabinet.rt.ru', 'www.alfastrah.ru',
                   'torgi.gov.ru', 'www.torgiasv.ru'):
        return 'Личное'
    if 'mts.ru' in low and 'yugra' in low:
        return 'Личное'
    # Фото
    if domain in ('photoprocenter.ru', 'www.canon.ru',
                   'www.fearlessphotographers.com'):
        return 'Личное'
    if 'joeyl.com' in low:
        return 'Личное'
    # Misc
    if 'omoimot.ru' in low:
        return 'Личное'

    # 3dnews MikroTik article
    if domain == 'www.3dnews.ru':
        return 'Дом и Сеть'
    if domain == 'www.technotrade.com.ua':
        return 'Дом и Сеть'
    if domain == 'sanotes.ru':
        return 'Дом и Сеть'
    if domain == 'www.lan23.ru':
        return 'Дом и Сеть'

    return 'Личное'  # catch-all into Личное


# ============================================================
# HELPERS
# ============================================================

def flatten_bookmarks(node, results=None):
    if results is None:
        results = []
    if node.get('type') == 'url':
        results.append(node)
    elif node.get('type') == 'folder':
        for child in node.get('children', []):
            flatten_bookmarks(child, results)
    return results

def make_folder(name, children=None):
    return {
        'children': children or [],
        'date_added': '13400000000000000',
        'date_last_used': '0',
        'date_modified': '0',
        'guid': str(uuid.uuid4()),
        'id': '0',
        'name': name,
        'type': 'folder',
    }

def reassign_ids(node, counter=None):
    if counter is None:
        counter = [1]
    node['id'] = str(counter[0])
    counter[0] += 1
    for child in node.get('children', []):
        reassign_ids(child, counter)

def regenerate_guids(node):
    node['guid'] = str(uuid.uuid4())
    for child in node.get('children', []):
        regenerate_guids(child)


# ============================================================
# MAIN
# ============================================================

with open(chrome_path, 'r', encoding='utf-8') as f:
    chrome_data = json.load(f)

all_bookmarks = []
for root_name in ('bookmark_bar', 'other', 'synced'):
    root = chrome_data['roots'].get(root_name, {})
    if root:
        all_bookmarks.extend(flatten_bookmarks(root))

with open(brave_path, 'r', encoding='utf-8') as f:
    brave_data = json.load(f)
for root_name in ('bookmark_bar', 'other', 'synced'):
    root = brave_data['roots'].get(root_name, {})
    if root:
        all_bookmarks.extend(flatten_bookmarks(root))

# Dedup by URL
seen = {}
for bm in all_bookmarks:
    url = bm.get('url', '')
    if url in seen:
        if bm.get('date_last_used', '0') > seen[url].get('date_last_used', '0'):
            seen[url] = bm
    else:
        seen[url] = bm

# Filter dead
alive = []
dead_count = 0
for url, bm in seen.items():
    if is_dead(url):
        dead_count += 1
    else:
        alive.append(bm)

# Fix URLs
for bm in alive:
    if 'chatgpt.com/c/' in bm.get('url', ''):
        bm['url'] = 'https://chatgpt.com/'
    if 'calendar.google.com' in bm.get('url', ''):
        bm['name'] = 'Google Calendar'

# Categorize
categories = {}
for bm in alive:
    cat = categorize(bm.get('name', ''), bm.get('url', ''))
    if cat == '_DEAD_':
        dead_count += 1
        continue
    categories.setdefault(cat, []).append(bm)

FOLDER_ORDER = [
    'AI', 'Крипта', 'BDO', 'Игры', 'Кино и Музыка',
    'Финансы', 'Покупки', 'Учёба', 'Путешествия',
    'Торрент', 'Сервисы', 'Дом и Сеть', 'Личное',
]

print(f'Всего уникальных: {len(seen)}')
print(f'Удалено мёртвых: {dead_count}')
print(f'Осталось: {sum(len(v) for v in categories.values())}')
print()

for cat in FOLDER_ORDER:
    items = categories.get(cat, [])
    if items:
        print(f'📁 {cat} ({len(items)})')
        for bm in sorted(items, key=lambda x: x.get('name', '').lower()):
            print(f'   {bm["name"][:55]}')

# Check for uncategorized
for cat in categories:
    if cat not in FOLDER_ORDER:
        print(f'⚠️ UNCATEGORIZED "{cat}": {len(categories[cat])} items')
        for bm in categories[cat]:
            print(f'   {bm["name"][:50]} | {bm["url"][:60]}')

# Build new bookmark bar
new_bar = []
for cat in FOLDER_ORDER:
    items = categories.get(cat, [])
    if not items:
        continue
    items.sort(key=lambda x: x.get('name', '').lower())
    new_bar.append(make_folder(cat, items))

# Write Chrome
chrome_new = copy.deepcopy(chrome_data)
chrome_new['roots']['bookmark_bar']['children'] = new_bar
chrome_new['roots']['bookmark_bar']['name'] = 'Панель закладок'
chrome_new['roots']['other']['children'] = []
if 'synced' in chrome_new['roots']:
    # Clean dead from synced too
    def clean_dead(node):
        if node.get('type') == 'folder':
            node['children'] = [c for c in node.get('children', [])
                                if c.get('type') != 'url' or not is_dead(c.get('url', ''))]
            for c in node.get('children', []):
                clean_dead(c)
    clean_dead(chrome_new['roots']['synced'])

counter = [1]
for rn in ('bookmark_bar', 'other', 'synced'):
    r = chrome_new['roots'].get(rn)
    if r:
        reassign_ids(r, counter)
chrome_new['checksum'] = ''

# Write Brave
brave_new = copy.deepcopy(brave_data)
brave_new['roots']['bookmark_bar']['children'] = copy.deepcopy(new_bar)
brave_new['roots']['bookmark_bar']['name'] = 'Закладки'
brave_new['roots']['other']['children'] = []
if 'synced' in brave_new['roots']:
    brave_new['roots']['synced']['children'] = []
counter = [1]
for rn in ('bookmark_bar', 'other', 'synced'):
    r = brave_new['roots'].get(rn)
    if r:
        reassign_ids(r, counter)
        regenerate_guids(r)
brave_new['checksum'] = ''

with open(chrome_path, 'w', encoding='utf-8') as f:
    json.dump(chrome_new, f, indent=3, ensure_ascii=False)
with open(brave_path, 'w', encoding='utf-8') as f:
    json.dump(brave_new, f, indent=3, ensure_ascii=False)

print(f'\n✅ Готово! {dead_count} удалено, {sum(len(v) for v in categories.values())} в {len([c for c in FOLDER_ORDER if categories.get(c)])} папках')
