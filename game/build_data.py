"""Builds names.json and regions.json from the game's text tables. Run enrich_regions.py after it.

Usage: python3 build_data.py [OUTDIR]
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TEXT = os.path.join(ROOT, 'game', 'files', 'text', 'text__db__%s.loc.tsv')

FACTION_KEYS = (
    "rom_aedui,rom_aestii,rom_anartes,rom_aorsoi,rom_arachosia,rom_ardhan,rom_ardiaei,"
    "rom_ardiaei_civil_war,rom_ardiaei_secession,rom_arevaci,rom_arevaci_civil_war,"
    "rom_arevaci_secession,rom_aria,rom_armenia,rom_armenia_civil_war,rom_armenia_secession,"
    "rom_artebartes,rom_arverni,rom_arverni_civil_war,rom_arverni_secession,rom_athens,"
    "rom_athens_civil_war,rom_athens_secession,rom_axum,rom_baktria,rom_baktria_civil_war,"
    "rom_baktria_secession,rom_bastarnae,rom_biephi,rom_bithynia,rom_blemmyes,rom_boii,"
    "rom_boii_civil_war,rom_boii_secession,rom_breuci,rom_brigantes,rom_budini,rom_caledones,"
    "rom_cantabri,rom_cappadocia,rom_carnutes,rom_carthage,rom_carthage_civil_war,"
    "rom_carthage_secession,rom_catiaroi,rom_celtici,rom_cessetani,rom_cherusci,rom_cimbri,"
    "rom_cimmeria,rom_cimmeria_civil_war,rom_cimmeria_secession,rom_colchis,rom_colchis_civil_war,"
    "rom_colchis_secession,rom_cyprus,rom_cyrenaica,rom_dahae,rom_daorsi,rom_delmatae,rom_demetae,"
    "rom_drangiana,rom_dumnonii,rom_ebdani,rom_edetani,rom_epirus,rom_epirus_civil_war,"
    "rom_epirus_secession,rom_eravisci,rom_etruscan,rom_frisii,rom_gaetuli,rom_galatia,"
    "rom_galatia_civil_war,rom_galatia_secession,rom_galleaci,rom_garamantia,rom_gerrhaea,rom_getae,"
    "rom_getae_civil_war,rom_getae_secession,rom_gutones,rom_helvetii,rom_himyar,rom_iceni,"
    "rom_iceni_civil_war,rom_iceni_secession,rom_insubres,rom_kartli,rom_khorasmii,rom_knossos,"
    "rom_kush,rom_kush_civil_war,rom_kush_secession,rom_libya,rom_liguria,rom_lugii,rom_lusitani,"
    "rom_lusitani_civil_war,rom_lusitani_secession,rom_ma_in,rom_macedon,rom_macedon_civil_war,"
    "rom_macedon_secession,rom_marcomanni,rom_masaesyli,rom_masaesyli_civil_war,"
    "rom_masaesyli_secession,rom_mascat,rom_massagetae,rom_massagetae_civil_war,"
    "rom_massagetae_secession,rom_massilia,rom_massilia_civil_war,rom_massilia_secession,rom_media,"
    "rom_media_atropatene,rom_meroe,rom_nabatea,rom_nabatea_civil_war,rom_nabatea_secession,"
    "rom_namnetes,rom_nasamones,rom_nervii,rom_nervii_civil_war,rom_nervii_secession,rom_nori,"
    "rom_nova_carthago,rom_odryssia,rom_odryssia_civil_war,rom_odryssia_secession,rom_parthava,"
    "rom_parthia,rom_parthia_civil_war,rom_parthia_secession,rom_pergamon,rom_pergamon_civil_war,"
    "rom_pergamon_secession,rom_persia,rom_pictones,rom_pontus,rom_pontus_civil_war,"
    "rom_pontus_secession,rom_ptolemaics,rom_ptolemaics_civil_war,rom_ptolemaics_secession,rom_qidri,"
    "rom_raeti,rom_rhodos,rom_rome,rom_rome_civil_war,rom_rome_secession,rom_roxolani,"
    "rom_roxolani_civil_war,rom_roxolani_secession,rom_rugii,rom_saba,rom_saba_civil_war,"
    "rom_saba_secession,rom_sagartia,rom_sardes,rom_scordisci,rom_scythia,rom_scythia_civil_war,"
    "rom_scythia_secession,rom_seleucid,rom_seleucid_civil_war,rom_seleucid_secession,rom_sequani,"
    "rom_siraces,rom_slave,rom_sparta,rom_sparta_civil_war,rom_sparta_secession,rom_suebi,"
    "rom_suebi_civil_war,rom_suebi_secession,rom_syracuse,rom_syracuse_civil_war,"
    "rom_syracuse_secession,rom_thyssagetae,rom_trapezos,rom_treverii,rom_triballi,rom_turdetani,"
    "rom_tylis,rom_tylis_civil_war,rom_tylis_secession,rom_veneti,rom_vivisci,rom_volcae"
).split(",")

def tsv(n):
    d = {}
    for l in open(TEXT % n, encoding='utf-8', errors='replace'):
        l = l.rstrip('\n')
        if '\t' in l:
            k, v = l.split('\t', 1)
            d[k] = v
    return d


def main(out):
    fac = tsv('factions')
    names = {k: fac['factions_screen_name_' + k] for k in FACTION_KEYS if 'factions_screen_name_' + k in fac}
    json.dump({'names': names}, open(os.path.join(out, 'names.json'), 'w'), indent=1, ensure_ascii=False)
    reg = tsv('regions')
    prov = tsv('provinces')
    provs = {k[len('provinces_onscreen_'):]: v for k, v in prov.items()}
    regions = {}
    seas = {}
    for k, v in reg.items():
        m = re.match(r'regions_onscreen_(rom_.+)$', k)
        if not m:
            continue
        key = m.group(1)
        if '_sea_' in key:
            seas[key] = v
            continue
        parts = key.split('_', 1)[1]
        best = None
        for p in provs:
            if p.startswith('rome_main_'):
                s = p[len('rome_main_'):]
                if (parts == s or parts.startswith(s + '_')) and (best is None or len(s) > len(best)):
                    best = s
        regions[key] = {'name': v, 'province_guess': best}
    json.dump({'land': regions, 'sea': seas}, open(os.path.join(out, 'regions.json'), 'w'), indent=1, ensure_ascii=False)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, 'game', 'data'))
