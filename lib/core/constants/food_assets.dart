import 'package:flutter/material.dart';
import 'colors.dart';

/// Registry and resolver for bundled botanical watercolor food illustrations.
class FoodAssets {
  const FoodAssets._();

  static const String _dir = 'assets/foods';

  /// All 246 bundled food asset paths keyed by canonical food ID.
  static const Map<String, String> byId = {
    'alpukat': '$_dir/alpukat.webp',
    'ampela': '$_dir/ampela.webp',
    'andaliman': '$_dir/andaliman.webp',
    'anggur': '$_dir/anggur.webp',
    'apple': '$_dir/apple.webp',
    'asam_jawa': '$_dir/asam_jawa.webp',
    'ayam_kampung': '$_dir/ayam_kampung.webp',
    'babat': '$_dir/babat.webp',
    'bakso_sapi': '$_dir/bakso_sapi.webp',
    'banana': '$_dir/banana.webp',
    'bawang_bombay': '$_dir/bawang_bombay.webp',
    'bawang_goreng': '$_dir/bawang_goreng.webp',
    'belimbing': '$_dir/belimbing.webp',
    'belut': '$_dir/belut.webp',
    'bengkuang': '$_dir/bengkuang.webp',
    'beras_ketan': '$_dir/beras_ketan.webp',
    'bihun': '$_dir/bihun.webp',
    'bit': '$_dir/bit.webp',
    'blewah': '$_dir/blewah.webp',
    'broccoli': '$_dir/broccoli.webp',
    'buah_naga': '$_dir/buah_naga.webp',
    'bubur_tim': '$_dir/bubur_tim.webp',
    'buncis': '$_dir/buncis.webp',
    'bunga_lawang': '$_dir/bunga_lawang.webp',
    'bunga_pala': '$_dir/bunga_pala.webp',
    'buni': '$_dir/buni.webp',
    'burung_puyuh': '$_dir/burung_puyuh.webp',
    'cabai_hijau': '$_dir/cabai_hijau.webp',
    'cabbage': '$_dir/cabbage.png',
    'carrot': '$_dir/carrot.webp',
    'cempedak': '$_dir/cempedak.webp',
    'cengkeh': '$_dir/cengkeh.webp',
    'cheese': '$_dir/cheese.png',
    'chicken': '$_dir/chicken.webp',
    'chili': '$_dir/chili.png',
    'ciplukan': '$_dir/ciplukan.webp',
    'corn': '$_dir/corn.webp',
    'cucumber': '$_dir/cucumber.png',
    'cuka': '$_dir/cuka.webp',
    'cumi_cumi': '$_dir/cumi_cumi.webp',
    'daging_bebek': '$_dir/daging_bebek.webp',
    'daging_kambing': '$_dir/daging_kambing.webp',
    'daging_kerbau': '$_dir/daging_kerbau.webp',
    'daging_sapi': '$_dir/daging_sapi.webp',
    'daun_bawang': '$_dir/daun_bawang.webp',
    'daun_jeruk': '$_dir/daun_jeruk.webp',
    'daun_katuk': '$_dir/daun_katuk.webp',
    'daun_kelor': '$_dir/daun_kelor.webp',
    'daun_kunyit': '$_dir/daun_kunyit.webp',
    'daun_melinjo': '$_dir/daun_melinjo.webp',
    'daun_pandan': '$_dir/daun_pandan.webp',
    'daun_pepaya': '$_dir/daun_pepaya.webp',
    'daun_salam': '$_dir/daun_salam.webp',
    'daun_talas': '$_dir/daun_talas.webp',
    'delima': '$_dir/delima.webp',
    'duku': '$_dir/duku.webp',
    'durian': '$_dir/durian.webp',
    'edamame': '$_dir/edamame.webp',
    'egg': '$_dir/egg.webp',
    'emping': '$_dir/emping.webp',
    'fish': '$_dir/fish.webp',
    'gandaria': '$_dir/gandaria.webp',
    'ganyong': '$_dir/ganyong.webp',
    'garlic': '$_dir/garlic.png',
    'gatot': '$_dir/gatot.webp',
    'gembili': '$_dir/gembili.webp',
    'genjer': '$_dir/genjer.webp',
    'greens': '$_dir/greens.png',
    'gula_merah': '$_dir/gula_merah.webp',
    'gula_pasir': '$_dir/gula_pasir.webp',
    'hati_ayam': '$_dir/hati_ayam.webp',
    'ikan_asin': '$_dir/ikan_asin.webp',
    'ikan_bandeng': '$_dir/ikan_bandeng.webp',
    'ikan_cakalang': '$_dir/ikan_cakalang.webp',
    'ikan_gurame': '$_dir/ikan_gurame.webp',
    'ikan_kakap': '$_dir/ikan_kakap.webp',
    'ikan_kembung': '$_dir/ikan_kembung.webp',
    'ikan_lele': '$_dir/ikan_lele.webp',
    'ikan_mas': '$_dir/ikan_mas.webp',
    'ikan_mujair': '$_dir/ikan_mujair.webp',
    'ikan_nila': '$_dir/ikan_nila.webp',
    'ikan_patin': '$_dir/ikan_patin.webp',
    'ikan_tenggiri': '$_dir/ikan_tenggiri.webp',
    'ikan_tongkol': '$_dir/ikan_tongkol.webp',
    'ikan_tuna': '$_dir/ikan_tuna.webp',
    'jahe': '$_dir/jahe.webp',
    'jali_jali': '$_dir/jali_jali.webp',
    'jambu_air': '$_dir/jambu_air.webp',
    'jambu_biji': '$_dir/jambu_biji.webp',
    'jambu_bol': '$_dir/jambu_bol.webp',
    'jamur_kancing': '$_dir/jamur_kancing.webp',
    'jamur_kuping': '$_dir/jamur_kuping.webp',
    'jamur_tiram': '$_dir/jamur_tiram.webp',
    'jantung_pisang': '$_dir/jantung_pisang.webp',
    'jengkol': '$_dir/jengkol.webp',
    'jeruk': '$_dir/jeruk.webp',
    'jeruk_bali': '$_dir/jeruk_bali.webp',
    'jeruk_nipis': '$_dir/jeruk_nipis.webp',
    'jewawut': '$_dir/jewawut.webp',
    'jintan': '$_dir/jintan.webp',
    'juwet': '$_dir/juwet.webp',
    'kacang_almond': '$_dir/kacang_almond.webp',
    'kacang_hijau': '$_dir/kacang_hijau.webp',
    'kacang_kedelai': '$_dir/kacang_kedelai.webp',
    'kacang_mede': '$_dir/kacang_mede.webp',
    'kacang_merah': '$_dir/kacang_merah.webp',
    'kacang_panjang': '$_dir/kacang_panjang.webp',
    'kacang_tanah': '$_dir/kacang_tanah.webp',
    'kacang_tolo': '$_dir/kacang_tolo.webp',
    'kapri': '$_dir/kapri.webp',
    'kapulaga': '$_dir/kapulaga.webp',
    'kayu_manis': '$_dir/kayu_manis.webp',
    'kecap_asin': '$_dir/kecap_asin.webp',
    'kecap_manis': '$_dir/kecap_manis.webp',
    'kecapi': '$_dir/kecapi.webp',
    'kecipir': '$_dir/kecipir.webp',
    'kedondong': '$_dir/kedondong.webp',
    'kelapa_muda': '$_dir/kelapa_muda.webp',
    'kelapa_parut': '$_dir/kelapa_parut.webp',
    'kemangi': '$_dir/kemangi.webp',
    'kembang_kol': '$_dir/kembang_kol.webp',
    'kembang_tahu': '$_dir/kembang_tahu.webp',
    'kemiri': '$_dir/kemiri.webp',
    'kencur': '$_dir/kencur.webp',
    'kenikir': '$_dir/kenikir.webp',
    'kentang_hitam': '$_dir/kentang_hitam.webp',
    'keong_sawah': '$_dir/keong_sawah.webp',
    'kepiting': '$_dir/kepiting.webp',
    'kerang': '$_dir/kerang.webp',
    'kersen': '$_dir/kersen.webp',
    'kerupuk': '$_dir/kerupuk.webp',
    'kesemek': '$_dir/kesemek.webp',
    'ketumbar': '$_dir/ketumbar.webp',
    'ketupat': '$_dir/ketupat.webp',
    'kiwi': '$_dir/kiwi.webp',
    'kluwek': '$_dir/kluwek.webp',
    'kol_ungu': '$_dir/kol_ungu.webp',
    'krakers': '$_dir/krakers.webp',
    'kunyit': '$_dir/kunyit.webp',
    'kurma': '$_dir/kurma.webp',
    'labu_kuning': '$_dir/labu_kuning.webp',
    'labu_siam': '$_dir/labu_siam.webp',
    'langsat': '$_dir/langsat.webp',
    'leci': '$_dir/leci.webp',
    'lemon': '$_dir/lemon.webp',
    'lengkeng': '$_dir/lengkeng.webp',
    'leunca': '$_dir/leunca.webp',
    'lobak': '$_dir/lobak.webp',
    'lontong': '$_dir/lontong.webp',
    'madu': '$_dir/madu.webp',
    'maizena': '$_dir/maizena.webp',
    'makaroni': '$_dir/makaroni.webp',
    'mangga': '$_dir/mangga.webp',
    'manggis': '$_dir/manggis.webp',
    'markisa': '$_dir/markisa.webp',
    'matoa': '$_dir/matoa.webp',
    'melinjo': '$_dir/melinjo.webp',
    'melon': '$_dir/melon.webp',
    'melon_oranye': '$_dir/melon_oranye.webp',
    'menteng': '$_dir/menteng.webp',
    'merica': '$_dir/merica.webp',
    'mi_kering': '$_dir/mi_kering.webp',
    'milk': '$_dir/milk.webp',
    'minyak_kelapa': '$_dir/minyak_kelapa.webp',
    'murbei': '$_dir/murbei.webp',
    'mushroom': '$_dir/mushroom.png',
    'nanas': '$_dir/nanas.webp',
    'nangka': '$_dir/nangka.webp',
    'nangka_muda': '$_dir/nangka_muda.webp',
    'nasi_hitam': '$_dir/nasi_hitam.webp',
    'nasi_jagung': '$_dir/nasi_jagung.webp',
    'nasi_kuning': '$_dir/nasi_kuning.webp',
    'nasi_merah': '$_dir/nasi_merah.webp',
    'nasi_uduk': '$_dir/nasi_uduk.webp',
    'noodlepack': '$_dir/noodlepack.png',
    'nori': '$_dir/nori.webp',
    'oat': '$_dir/oat.webp',
    'oil': '$_dir/oil.png',
    'oncom': '$_dir/oncom.webp',
    'onion': '$_dir/onion.png',
    'pack': '$_dir/pack.png',
    'pala': '$_dir/pala.webp',
    'papeda': '$_dir/papeda.webp',
    'paprika': '$_dir/paprika.webp',
    'pare': '$_dir/pare.webp',
    'paru': '$_dir/paru.webp',
    'pepaya': '$_dir/pepaya.webp',
    'pepaya_muda': '$_dir/pepaya_muda.webp',
    'petai': '$_dir/petai.webp',
    'petis': '$_dir/petis.webp',
    'pir': '$_dir/pir.webp',
    'pisang_kepok': '$_dir/pisang_kepok.webp',
    'pisang_tanduk': '$_dir/pisang_tanduk.webp',
    'potato': '$_dir/potato.webp',
    'pucuk_labu': '$_dir/pucuk_labu.webp',
    'rambutan': '$_dir/rambutan.webp',
    'rebon': '$_dir/rebon.webp',
    'rice': '$_dir/rice.webp',
    'roti_gandum': '$_dir/roti_gandum.webp',
    'roti_tawar': '$_dir/roti_tawar.webp',
    'rumput_laut': '$_dir/rumput_laut.webp',
    'sagu': '$_dir/sagu.webp',
    'salak': '$_dir/salak.webp',
    'salmon': '$_dir/salmon.webp',
    'santan': '$_dir/santan.webp',
    'saus_sambal': '$_dir/saus_sambal.webp',
    'saus_tiram': '$_dir/saus_tiram.webp',
    'sawo': '$_dir/sawo.webp',
    'sawo_kecik': '$_dir/sawo_kecik.webp',
    'seledri': '$_dir/seledri.webp',
    'semangka': '$_dir/semangka.webp',
    'serai': '$_dir/serai.webp',
    'shrimp': '$_dir/shrimp.png',
    'sirsak': '$_dir/sirsak.webp',
    'sorgum': '$_dir/sorgum.webp',
    'soun': '$_dir/soun.webp',
    'spageti': '$_dir/spageti.webp',
    'spinach': '$_dir/spinach.webp',
    'srikaya': '$_dir/srikaya.webp',
    'strawberry': '$_dir/strawberry.webp',
    'sukun': '$_dir/sukun.webp',
    'suweg': '$_dir/suweg.webp',
    'takokak': '$_dir/takokak.webp',
    'tauco': '$_dir/tauco.webp',
    'tauge': '$_dir/tauge.webp',
    'telur_asin': '$_dir/telur_asin.webp',
    'telur_bebek': '$_dir/telur_bebek.webp',
    'telur_puyuh': '$_dir/telur_puyuh.webp',
    'tempe': '$_dir/tempe.webp',
    'tempe_gembus': '$_dir/tempe_gembus.webp',
    'temulawak': '$_dir/temulawak.webp',
    'tepung_sagu': '$_dir/tepung_sagu.webp',
    'tepung_singkong': '$_dir/tepung_singkong.webp',
    'terasi': '$_dir/terasi.webp',
    'teri_nasi': '$_dir/teri_nasi.webp',
    'terong_bulat': '$_dir/terong_bulat.webp',
    'terong_hijau': '$_dir/terong_hijau.webp',
    'terong_ungu': '$_dir/terong_ungu.webp',
    'tiwul': '$_dir/tiwul.webp',
    'tofu': '$_dir/tofu.webp',
    'tomato': '$_dir/tomato.webp',
    'ubi_jalar': '$_dir/ubi_jalar.webp',
    'ubi_ungu': '$_dir/ubi_ungu.webp',
    'usus_ayam': '$_dir/usus_ayam.webp',
    'uwi': '$_dir/uwi.webp',
    'wijen': '$_dir/wijen.webp',
  };

  /// Keyword-to-asset lookup ordered from specific phrases to general terms.
  static const List<MapEntry<String, String>> _keywordToId = [
    MapEntry('bawang putih', 'garlic'),
    MapEntry('bawang merah', 'onion'),
    MapEntry('bawang bombay', 'bawang_bombay'),
    MapEntry('bawang bombai', 'bawang_bombay'),
    MapEntry('bawang goreng', 'bawang_goreng'),
    MapEntry('daun bawang', 'daun_bawang'),
    MapEntry('daun pepaya', 'daun_pepaya'),
    MapEntry('daun katuk', 'daun_katuk'),
    MapEntry('daun melinjo', 'daun_melinjo'),
    MapEntry('daun talas', 'daun_talas'),
    MapEntry('daun kelor', 'daun_kelor'),
    MapEntry('daun salam', 'daun_salam'),
    MapEntry('daun jeruk', 'daun_jeruk'),
    MapEntry('daun pandan', 'daun_pandan'),
    MapEntry('daun kunyit', 'daun_kunyit'),
    MapEntry('pucuk labu', 'pucuk_labu'),
    MapEntry('sawi putih', 'cabbage'),
    MapEntry('sawi hijau', 'greens'),
    MapEntry('sayur asem', 'corn'),
    MapEntry('kol ungu', 'kol_ungu'),
    MapEntry('kembang kol', 'kembang_kol'),
    MapEntry('terong hijau', 'terong_hijau'),
    MapEntry('terong bulat', 'terong_bulat'),
    MapEntry('terong ungu', 'terong_ungu'),
    MapEntry('terong', 'terong_ungu'),
    MapEntry('nangka muda', 'nangka_muda'),
    MapEntry('pepaya muda', 'pepaya_muda'),
    MapEntry('jantung pisang', 'jantung_pisang'),
    MapEntry('rumput laut', 'rumput_laut'),
    MapEntry('kacang panjang', 'kacang_panjang'),
    MapEntry('labu kuning', 'labu_kuning'),
    MapEntry('labu siam', 'labu_siam'),
    MapEntry('jamur tiram', 'jamur_tiram'),
    MapEntry('jamur kuping', 'jamur_kuping'),
    MapEntry('jamur kancing', 'jamur_kancing'),
    MapEntry('jambu bol', 'jambu_bol'),
    MapEntry('jambu biji', 'jambu_biji'),
    MapEntry('jambu air', 'jambu_air'),
    MapEntry('jambu', 'jambu_biji'),
    MapEntry('jeruk bali', 'jeruk_bali'),
    MapEntry('jeruk nipis', 'jeruk_nipis'),
    MapEntry('jeruk', 'jeruk'),
    MapEntry('buah naga', 'buah_naga'),
    MapEntry('sawo kecik', 'sawo_kecik'),
    MapEntry('kelapa muda', 'kelapa_muda'),
    MapEntry('kelapa parut', 'kelapa_parut'),
    MapEntry('minyak kelapa', 'minyak_kelapa'),
    MapEntry('nasi merah', 'nasi_merah'),
    MapEntry('beras merah', 'nasi_merah'),
    MapEntry('nasi hitam', 'nasi_hitam'),
    MapEntry('nasi jagung', 'nasi_jagung'),
    MapEntry('nasi kuning', 'nasi_kuning'),
    MapEntry('nasi uduk', 'nasi_uduk'),
    MapEntry('nasi tutuk', 'rice'),
    MapEntry('beras ketan', 'beras_ketan'),
    MapEntry('bubur tim', 'bubur_tim'),
    MapEntry('bubur', 'bubur_tim'),
    MapEntry('ubi ungu', 'ubi_ungu'),
    MapEntry('ubi jalar', 'ubi_jalar'),
    MapEntry('ubi', 'ubi_jalar'),
    MapEntry('kentang hitam', 'kentang_hitam'),
    MapEntry('pisang tanduk', 'pisang_tanduk'),
    MapEntry('pisang kepok', 'pisang_kepok'),
    MapEntry('tepung singkong', 'tepung_singkong'),
    MapEntry('tepung sagu', 'tepung_sagu'),
    MapEntry('tepung maizena', 'maizena'),
    MapEntry('roti gandum', 'roti_gandum'),
    MapEntry('roti tawar', 'roti_tawar'),
    MapEntry('roti', 'roti_tawar'),
    MapEntry('mi kering', 'mi_kering'),
    MapEntry('mie kering', 'mi_kering'),
    MapEntry('mie telur', 'mi_kering'),
    MapEntry('mie', 'noodlepack'),
    MapEntry('spaghetti', 'spageti'),
    MapEntry('spageti', 'spageti'),
    MapEntry('pasta', 'spageti'),
    MapEntry('makaroni', 'makaroni'),
    MapEntry('bihun', 'bihun'),
    MapEntry('soun', 'soun'),
    MapEntry('ayam kampung', 'ayam_kampung'),
    MapEntry('hati ayam', 'hati_ayam'),
    MapEntry('usus ayam', 'usus_ayam'),
    MapEntry('daging bebek', 'daging_bebek'),
    MapEntry('bebek', 'daging_bebek'),
    MapEntry('burung puyuh', 'burung_puyuh'),
    MapEntry('daging sapi', 'daging_sapi'),
    MapEntry('sapi', 'daging_sapi'),
    MapEntry('daging kerbau', 'daging_kerbau'),
    MapEntry('daging kambing', 'daging_kambing'),
    MapEntry('kambing', 'daging_kambing'),
    MapEntry('bakso sapi', 'bakso_sapi'),
    MapEntry('bakso', 'bakso_sapi'),
    MapEntry('telur bebek', 'telur_bebek'),
    MapEntry('telur puyuh', 'telur_puyuh'),
    MapEntry('telur asin', 'telur_asin'),
    MapEntry('pecel lele', 'ikan_lele'),
    MapEntry('ikan lele', 'ikan_lele'),
    MapEntry('lele', 'ikan_lele'),
    MapEntry('ikan gurame', 'ikan_gurame'),
    MapEntry('gurame', 'ikan_gurame'),
    MapEntry('ikan tenggiri', 'ikan_tenggiri'),
    MapEntry('tenggiri', 'ikan_tenggiri'),
    MapEntry('ikan kembung', 'ikan_kembung'),
    MapEntry('kembung', 'ikan_kembung'),
    MapEntry('ikan nila', 'ikan_nila'),
    MapEntry('nila', 'ikan_nila'),
    MapEntry('ikan mujair', 'ikan_mujair'),
    MapEntry('mujair', 'ikan_mujair'),
    MapEntry('ikan bandeng', 'ikan_bandeng'),
    MapEntry('bandeng', 'ikan_bandeng'),
    MapEntry('ikan tongkol', 'ikan_tongkol'),
    MapEntry('tongkol', 'ikan_tongkol'),
    MapEntry('ikan cakalang', 'ikan_cakalang'),
    MapEntry('cakalang', 'ikan_cakalang'),
    MapEntry('ikan tuna', 'ikan_tuna'),
    MapEntry('tuna', 'ikan_tuna'),
    MapEntry('ikan patin', 'ikan_patin'),
    MapEntry('patin', 'ikan_patin'),
    MapEntry('ikan kakap', 'ikan_kakap'),
    MapEntry('kakap', 'ikan_kakap'),
    MapEntry('ikan mas', 'ikan_mas'),
    MapEntry('ikan asin', 'ikan_asin'),
    MapEntry('teri nasi', 'teri_nasi'),
    MapEntry('ikan teri', 'teri_nasi'),
    MapEntry('teri', 'teri_nasi'),
    MapEntry('salmon', 'salmon'),
    MapEntry('cumi-cumi', 'cumi_cumi'),
    MapEntry('cumi', 'cumi_cumi'),
    MapEntry('keong sawah', 'keong_sawah'),
    MapEntry('tempe gembus', 'tempe_gembus'),
    MapEntry('kembang tahu', 'kembang_tahu'),
    MapEntry('kacang tolo', 'kacang_tolo'),
    MapEntry('kacang hijau', 'kacang_hijau'),
    MapEntry('kacang merah', 'kacang_merah'),
    MapEntry('kacang kedelai', 'kacang_kedelai'),
    MapEntry('kedelai', 'kacang_kedelai'),
    MapEntry('kacang mede', 'kacang_mede'),
    MapEntry('kacang mente', 'kacang_mede'),
    MapEntry('kacang tanah', 'kacang_tanah'),
    MapEntry('kacang almond', 'kacang_almond'),
    MapEntry('almond', 'kacang_almond'),
    MapEntry('cabai hijau', 'cabai_hijau'),
    MapEntry('cabe hijau', 'cabai_hijau'),
    MapEntry('bunga pala', 'bunga_pala'),
    MapEntry('kayu manis', 'kayu_manis'),
    MapEntry('bunga lawang', 'bunga_lawang'),
    MapEntry('asam jawa', 'asam_jawa'),
    MapEntry('kecap asin', 'kecap_asin'),
    MapEntry('kecap manis', 'kecap_manis'),
    MapEntry('kecap', 'kecap_manis'),
    MapEntry('saus tiram', 'saus_tiram'),
    MapEntry('saus sambal', 'saus_sambal'),
    MapEntry('gula pasir', 'gula_pasir'),
    MapEntry('gula merah', 'gula_merah'),
    MapEntry('gula aren', 'gula_merah'),
    MapEntry('gula jawa', 'gula_merah'),
    MapEntry('gula', 'gula_pasir'),
    MapEntry('melon oranye', 'melon_oranye'),
    MapEntry('cantaloupe', 'melon_oranye'),
    MapEntry('susu tawar', 'milk'),
    MapEntry('andaliman', 'andaliman'),
    MapEntry('belimbing', 'belimbing'),
    MapEntry('bengkuang', 'bengkuang'),
    MapEntry('cumi cumi', 'cumi_cumi'),
    MapEntry('jali jali', 'jali_jali'),
    MapEntry('kedondong', 'kedondong'),
    MapEntry('temulawak', 'temulawak'),
    MapEntry('cempedak', 'cempedak'),
    MapEntry('ciplukan', 'ciplukan'),
    MapEntry('gandaria', 'gandaria'),
    MapEntry('kapulaga', 'kapulaga'),
    MapEntry('kepiting', 'kepiting'),
    MapEntry('ketumbar', 'ketumbar'),
    MapEntry('lengkeng', 'lengkeng'),
    MapEntry('rambutan', 'rambutan'),
    MapEntry('semangka', 'semangka'),
    MapEntry('alpukat', 'alpukat'),
    MapEntry('cengkeh', 'cengkeh'),
    MapEntry('edamame', 'edamame'),
    MapEntry('ganyong', 'ganyong'),
    MapEntry('gembili', 'gembili'),
    MapEntry('jengkol', 'jengkol'),
    MapEntry('jewawut', 'jewawut'),
    MapEntry('kecipir', 'kecipir'),
    MapEntry('kemangi', 'kemangi'),
    MapEntry('kenikir', 'kenikir'),
    MapEntry('kerupuk', 'kerupuk'),
    MapEntry('kesemek', 'kesemek'),
    MapEntry('ketupat', 'ketupat'),
    MapEntry('krakers', 'krakers'),
    MapEntry('langsat', 'langsat'),
    MapEntry('lontong', 'lontong'),
    MapEntry('maizena', 'maizena'),
    MapEntry('manggis', 'manggis'),
    MapEntry('markisa', 'markisa'),
    MapEntry('melinjo', 'melinjo'),
    MapEntry('menteng', 'menteng'),
    MapEntry('paprika', 'paprika'),
    MapEntry('seledri', 'seledri'),
    MapEntry('srikaya', 'srikaya'),
    MapEntry('takokak', 'takokak'),
    MapEntry('ampela', 'ampela'),
    MapEntry('anggur', 'anggur'),
    MapEntry('blewah', 'blewah'),
    MapEntry('buncis', 'buncis'),
    MapEntry('delima', 'delima'),
    MapEntry('durian', 'durian'),
    MapEntry('emping', 'emping'),
    MapEntry('genjer', 'genjer'),
    MapEntry('jintan', 'jintan'),
    MapEntry('kecapi', 'kecapi'),
    MapEntry('kemiri', 'kemiri'),
    MapEntry('kencur', 'kencur'),
    MapEntry('kerang', 'kerang'),
    MapEntry('kersen', 'kersen'),
    MapEntry('kluwek', 'kluwek'),
    MapEntry('kunyit', 'kunyit'),
    MapEntry('leunca', 'leunca'),
    MapEntry('mangga', 'mangga'),
    MapEntry('merica', 'merica'),
    MapEntry('murbei', 'murbei'),
    MapEntry('nangka', 'nangka'),
    MapEntry('papeda', 'papeda'),
    MapEntry('pepaya', 'pepaya'),
    MapEntry('santan', 'santan'),
    MapEntry('sirsak', 'sirsak'),
    MapEntry('sorgum', 'sorgum'),
    MapEntry('terasi', 'terasi'),
    MapEntry('babat', 'babat'),
    MapEntry('belut', 'belut'),
    MapEntry('gatot', 'gatot'),
    MapEntry('juwet', 'juwet'),
    MapEntry('kapri', 'kapri'),
    MapEntry('kurma', 'kurma'),
    MapEntry('lemon', 'lemon'),
    MapEntry('lobak', 'lobak'),
    MapEntry('matoa', 'matoa'),
    MapEntry('melon', 'melon'),
    MapEntry('nanas', 'nanas'),
    MapEntry('oncom', 'oncom'),
    MapEntry('petai', 'petai'),
    MapEntry('petis', 'petis'),
    MapEntry('rebon', 'rebon'),
    MapEntry('salak', 'salak'),
    MapEntry('serai', 'serai'),
    MapEntry('sukun', 'sukun'),
    MapEntry('suweg', 'suweg'),
    MapEntry('tauco', 'tauco'),
    MapEntry('tiwul', 'tiwul'),
    MapEntry('wijen', 'wijen'),
    MapEntry('buni', 'buni'),
    MapEntry('cuka', 'cuka'),
    MapEntry('duku', 'duku'),
    MapEntry('jahe', 'jahe'),
    MapEntry('kiwi', 'kiwi'),
    MapEntry('madu', 'madu'),
    MapEntry('nori', 'nori'),
    MapEntry('pala', 'pala'),
    MapEntry('pare', 'pare'),
    MapEntry('paru', 'paru'),
    MapEntry('sagu', 'sagu'),
    MapEntry('sawo', 'sawo'),
    MapEntry('bit', 'bit'),
    MapEntry('oat', 'oat'),
    MapEntry('pir', 'pir'),
    MapEntry('uwi', 'uwi'),
    MapEntry('pepes', 'fish'),
    MapEntry('sarden', 'fish'),
    MapEntry('ikan', 'fish'),
    MapEntry('udang', 'shrimp'),
    MapEntry('ayam', 'chicken'),
    MapEntry('nugget', 'chicken'),
    MapEntry('soto', 'chicken'),
    MapEntry('telur', 'egg'),
    MapEntry('omelet', 'egg'),
    MapEntry('dadar', 'egg'),
    MapEntry('tempe', 'tempe'),
    MapEntry('tahu', 'tofu'),
    MapEntry('beras', 'rice'),
    MapEntry('nasi', 'rice'),
    MapEntry('wortel', 'carrot'),
    MapEntry('brokoli', 'broccoli'),
    MapEntry('bayam', 'spinach'),
    MapEntry('kangkung', 'spinach'),
    MapEntry('tomat', 'tomato'),
    MapEntry('kentang', 'potato'),
    MapEntry('perkedel', 'potato'),
    MapEntry('jagung', 'corn'),
    MapEntry('pisang', 'banana'),
    MapEntry('stroberi', 'strawberry'),
    MapEntry('berry', 'strawberry'),
    MapEntry('apel', 'apple'),
    MapEntry('susu', 'milk'),
    MapEntry('yogurt', 'milk'),
    MapEntry('yoghurt', 'milk'),
    MapEntry('keju', 'cheese'),
    MapEntry('jamur', 'mushroom'),
    MapEntry('timun', 'cucumber'),
    MapEntry('mentimun', 'cucumber'),
    MapEntry('lalapan', 'cucumber'),
    MapEntry('salad', 'cucumber'),
    MapEntry('kol', 'cabbage'),
    MapEntry('kubis', 'cabbage'),
    MapEntry('sawi', 'greens'),
    MapEntry('cabai', 'chili'),
    MapEntry('cabe', 'chili'),
    MapEntry('sambal', 'chili'),
    MapEntry('minyak', 'oil'),
    MapEntry('bawang', 'onion'),
    MapEntry('pete', 'petai'),
    MapEntry('tauge', 'tauge'),
    MapEntry('toge', 'tauge'),
    MapEntry('kecambah', 'tauge'),
    MapEntry('lada', 'merica'),
    MapEntry('jinten', 'jintan'),
    MapEntry('kluwak', 'kluwek'),
    MapEntry('sereh', 'serai'),
    MapEntry('oatmeal', 'oat'),
    MapEntry('cracker', 'krakers'),
    MapEntry('biskuit', 'krakers'),
    MapEntry('krupuk', 'kerupuk'),
    MapEntry('leci', 'leci'),
    MapEntry('kelengkeng', 'lengkeng'),
    MapEntry('garam', 'pack'),
    MapEntry('bumbu', 'pack'),
    MapEntry('rempah', 'pack'),
    MapEntry('sup', 'carrot'),
    MapEntry('sop', 'carrot'),
    MapEntry('sayur', 'greens'),
    MapEntry('buah', 'apple'),
    MapEntry('piring', 'rice'),
    MapEntry('gizi', 'broccoli'),
    MapEntry('makan', 'rice'),
  ];

  /// Maps specific food icon IDs back to the 28 Mini Market store product IDs
  /// so recipe-to-cart and pantry matching stay seamlessly connected.
  static String? toMarketProductId(String? foodId) {
    if (foodId == null || foodId.isEmpty) return null;
    if (_marketProductIds.contains(foodId)) return foodId;

    if (foodId.startsWith('ikan_') ||
        foodId == 'salmon' ||
        foodId == 'belut' ||
        foodId == 'teri_nasi') {
      return 'fish';
    }
    if (foodId == 'cumi_cumi' ||
        foodId == 'kerang' ||
        foodId == 'kepiting' ||
        foodId == 'rebon' ||
        foodId == 'keong_sawah') {
      return 'shrimp';
    }
    if (foodId.startsWith('ayam_') ||
        foodId == 'hati_ayam' ||
        foodId == 'ampela' ||
        foodId == 'usus_ayam' ||
        foodId.startsWith('daging_') ||
        foodId == 'burung_puyuh' ||
        foodId == 'bakso_sapi' ||
        foodId == 'babat' ||
        foodId == 'paru') {
      return 'chicken';
    }
    if (foodId.startsWith('telur_')) return 'egg';
    if (foodId.startsWith('nasi_') ||
        foodId == 'beras_ketan' ||
        foodId == 'bubur_tim' ||
        foodId == 'lontong' ||
        foodId == 'ketupat' ||
        foodId == 'tiwul' ||
        foodId == 'papeda' ||
        foodId == 'oat' ||
        foodId == 'sorgum' ||
        foodId == 'jali_jali' ||
        foodId == 'jewawut' ||
        foodId == 'roti_tawar' ||
        foodId == 'roti_gandum' ||
        foodId == 'krakers') {
      return 'rice';
    }
    if (foodId == 'mi_kering' ||
        foodId == 'bihun' ||
        foodId == 'soun' ||
        foodId == 'makaroni' ||
        foodId == 'spageti') {
      return 'noodlepack';
    }
    if (foodId == 'ubi_jalar' ||
        foodId == 'ubi_ungu' ||
        foodId == 'kentang_hitam' ||
        foodId == 'gembili' ||
        foodId == 'uwi' ||
        foodId == 'ganyong' ||
        foodId == 'suweg' ||
        foodId == 'sukun') {
      return 'potato';
    }
    if (foodId.startsWith('pisang_')) return 'banana';
    if (foodId.startsWith('jamur_')) return 'mushroom';
    if (foodId == 'kol_ungu' || foodId == 'kembang_kol') return 'cabbage';
    if (foodId == 'cabai_hijau') return 'chili';
    if (foodId == 'minyak_kelapa') return 'oil';
    if (foodId == 'bawang_bombay' ||
        foodId == 'bawang_goreng' ||
        foodId == 'daun_bawang') {
      return 'onion';
    }
    if (foodId == 'tempe_gembus' || foodId == 'oncom') return 'tempe';
    if (foodId == 'kembang_tahu') return 'tofu';
    if (foodId.startsWith('daun_') ||
        foodId.startsWith('terong_') ||
        foodId == 'buncis' ||
        foodId == 'kacang_panjang' ||
        foodId == 'kecipir' ||
        foodId == 'kapri' ||
        foodId == 'labu_kuning' ||
        foodId == 'labu_siam' ||
        foodId == 'pare' ||
        foodId == 'lobak' ||
        foodId == 'bit' ||
        foodId == 'paprika' ||
        foodId == 'tauge' ||
        foodId == 'genjer' ||
        foodId == 'kenikir' ||
        foodId == 'pucuk_labu' ||
        foodId == 'leunca' ||
        foodId == 'takokak' ||
        foodId == 'jengkol' ||
        foodId == 'petai' ||
        foodId == 'nangka_muda' ||
        foodId == 'pepaya_muda' ||
        foodId == 'jantung_pisang' ||
        foodId == 'melinjo' ||
        foodId == 'rumput_laut' ||
        foodId == 'nori' ||
        foodId == 'seledri' ||
        foodId == 'kemangi' ||
        foodId == 'edamame') {
      return 'greens';
    }
    if (foodId == 'sagu' ||
        foodId == 'tepung_sagu' ||
        foodId == 'tepung_singkong' ||
        foodId == 'maizena' ||
        foodId == 'santan' ||
        foodId == 'kelapa_parut' ||
        foodId == 'gula_pasir' ||
        foodId == 'gula_merah' ||
        foodId == 'madu' ||
        foodId == 'kecap_manis' ||
        foodId == 'kecap_asin' ||
        foodId == 'saus_tiram' ||
        foodId == 'saus_sambal' ||
        foodId == 'cuka' ||
        foodId == 'petis' ||
        foodId == 'tauco' ||
        foodId == 'terasi' ||
        foodId == 'jahe' ||
        foodId == 'kunyit' ||
        foodId == 'kencur' ||
        foodId == 'temulawak' ||
        foodId == 'serai' ||
        foodId == 'ketumbar' ||
        foodId == 'merica' ||
        foodId == 'jintan' ||
        foodId == 'pala' ||
        foodId == 'bunga_pala' ||
        foodId == 'cengkeh' ||
        foodId == 'kayu_manis' ||
        foodId == 'kapulaga' ||
        foodId == 'bunga_lawang' ||
        foodId == 'kemiri' ||
        foodId == 'kluwek' ||
        foodId == 'asam_jawa' ||
        foodId == 'andaliman' ||
        foodId == 'wijen' ||
        foodId == 'kerupuk' ||
        foodId == 'emping' ||
        foodId == 'gatot' ||
        foodId.startsWith('kacang_')) {
      return 'pack';
    }
    // Remaining tropical & local fruits map to the fruit aisle (apple)
    return 'apple';
  }

  static const Set<String> _marketProductIds = {
    'apple', 'banana', 'broccoli', 'cabbage', 'carrot', 'cheese', 'chicken',
    'chili', 'corn', 'cucumber', 'egg', 'fish', 'garlic', 'greens', 'milk',
    'mushroom', 'noodlepack', 'oil', 'onion', 'pack', 'potato', 'rice',
    'shrimp', 'spinach', 'strawberry', 'tempe', 'tofu', 'tomato',
    // Expanded Resep Sehat catalog products
    'labu_siam', 'kacang_panjang', 'buncis', 'labu_kuning', 'daun_kelor',
    'daun_melinjo', 'kemangi', 'terong_ungu', 'pepaya', 'alpukat', 'jeruk',
    'semangka', 'ikan_kembung', 'ikan_lele', 'ikan_nila', 'daging_sapi',
    'oncom', 'telur_puyuh', 'nasi_merah', 'ubi_ungu', 'oat', 'jahe', 'kunyit',
    'serai', 'kencur', 'asam_jawa', 'kayu_manis', 'santan', 'madu',
  };

  /// Returns a canonical food asset ID for an ID or free-text food/recipe name.
  static String? resolveId(String? idOrName) {
    if (idOrName == null) return null;
    final normalized = idOrName.trim().toLowerCase();
    if (normalized.isEmpty) return null;

    if (byId.containsKey(normalized)) return normalized;

    for (final entry in _keywordToId) {
      if (normalized.contains(entry.key)) {
        return entry.value;
      }
    }
    return null;
  }

  /// Returns an asset path for a canonical ID or free-text food/recipe title.
  static String? resolvePath(String? idOrName) {
    final id = resolveId(idOrName);
    return id == null ? null : byId[id];
  }

  /// Extracts unique canonical food IDs recognized from a list of recipe
  /// ingredient lines (preserving encounter order).
  static List<String> resolveIdsFromIngredients(Iterable<String> ingredients) {
    final ids = <String>[];
    final seen = <String>{};
    for (final raw in ingredients) {
      final id = resolveId(raw);
      if (id != null && seen.add(id)) {
        ids.add(id);
      }
    }
    return ids;
  }
}

/// Displays a bundled food illustration with graceful fallback to an emoji or icon.
class FoodAssetImage extends StatelessWidget {
  final String? foodIdOrName;
  final double size;
  final String? fallbackEmoji;
  final IconData fallbackIcon;
  final BoxFit fit;

  const FoodAssetImage({
    super.key,
    required this.foodIdOrName,
    this.size = 56,
    this.fallbackEmoji,
    this.fallbackIcon = Icons.restaurant_outlined,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final path = FoodAssets.resolvePath(foodIdOrName);
    if (path == null) return _buildFallback();

    return Image.asset(
      path,
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (_, _, _) => _buildFallback(),
    );
  }

  Widget _buildFallback() {
    if (fallbackEmoji != null && fallbackEmoji!.trim().isNotEmpty) {
      return Text(
        fallbackEmoji!,
        style: TextStyle(fontSize: size * 0.55),
      );
    }
    return Icon(
      fallbackIcon,
      size: size * 0.52,
      color: AppColors.primary,
    );
  }
}
