"""Liga a ficha própria (scripts/fichas/<id>.gd) ao kit do lutador: tira os poderes pd_* da 5.10.47 e escreve os da ficha.
Rodar da pasta fudjango-fight: python3 tools/ficha_kit.py [id...]   (sem nome = todos os daqui). Pode rodar de novo sem duplicar."""
import json, re, sys
BOTOES = ("meia", "volta", "frente", "baixo", "tras"); CMD = ("↓↘→ + SP", "↓↙← + SP", "→→ + SP", "↓↓ + SP", "←→ + SP")
K = {
"mathias": ([("ma_balde", "Balde de Tinta", "paint", "a mancha deixa o adversário lento"), ("ma_pincelada", "Pincelada Dupla", "paint", "duas pinceladas largas"), ("ma_aquarela", "Deslize na Aquarela", "paint", "escorrega na tinta e atropela"), ("ma_moldura", "Moldura Surpresa", "paint", "um quadro sobe do chão e joga para o alto"), ("ma_retrato", "Autorretrato", "paint", "espera o golpe, a tela recebe e ele responde")],
  {"perto": [1, 2, 3, 1], "meio": [2, 3, 1], "longe": [0, 3]}, ("Quadro Vivo", "quadro_vivo", "Explosão de Cores", "explosao_cores")),
"gaston": ([("ga_queijo", "Queijo Bumerangue", "pasta", "o queijo vai girando e volta"), ("ga_cauda", "Chicote de Cauda Duplo", "rock", "duas chicotadas"), ("ga_patins", "Patins de Queijo", "pasta", "vem de patins e atropela"), ("ga_bueiro", "Bueiro Surpresa", "rock", "a tampa do bueiro voa debaixo do adversário"), ("ga_ratoeira", "Ratoeira", "star", "prende de longe e puxa")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Invasão dos Ratos", "invasao_ratos", "Entrega Expressa", "entrega_expressa")),
"nikoloco": ([("ni_canhao", "Bala de Canhão", "rock", "uma bala pesada vai reto"), ("ni_chinelada", "Chinelada Dupla", "star", "uma chinelada em cada balanço"), ("ni_barril", "Barril Rolante", "rock", "vem em cima do barril e atropela"), ("ni_garrafas", "Chuva de Garrafas", "vidro", "três garrafas caem na cabeça"), ("ni_gancho", "Gancho do Pirata", "splash", "fisga de longe e puxa")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Polvo Gigante", "polvo_gigante", "Prancha do Capitão", "prancha_capitao")),
"mamacadela": ([("mc_luvas", "Rajada de Luvas", "star", "três luvas de boxe, uma atrás da outra"), ("mc_corrente", "Corrente de Ouro", "coin", "duas chicotadas com a corrente"), ("mc_passinho", "Passinho na Pista", "note", "desliza no piso de luz e atropela"), ("mc_grave", "Caixa de Grave", "ring", "uma caixa de som sobe do chão e joga para o alto"), ("mc_fone", "Cabo do Fone", "note", "prende de longe e puxa para dançar")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Nocaute no Ringue", "nocaute_ringue", "Trio Elétrico", "trio_eletrico")),
"evilasio": ([("ev_coroa", "Coroa Bumerangue", "coin", "a coroa vai girando e volta"), ("ev_berimbau", "Berimbau Duplo", "note", "duas batidas de berimbau"), ("ev_tapete", "Tapete Real", "coin", "desliza no tapete vermelho e derruba por baixo"), ("ev_gelo", "Chuva de Gelo", "gelo", "três pedras de gelo do copo caem na cabeça"), ("ev_ginga", "Ginga do Rei", "wind", "espera o golpe na ginga e responde")],
  {"perto": [1, 2, 3, 1], "meio": [2, 3, 1], "longe": [0, 3]}, ("Churrasco da Resenha", "churrasco_rei", "Paredão da Resenha", "paredao_rei")),
"fabio": ([("fa_tromba", "Tromba d'Água", "splash", "um redemoinho do mar atravessa a tela"), ("fa_prancha", "Pranchada Dupla", "splash", "duas pancadas com a prancha"), ("fa_jet", "Jet Ski", "splash", "vem de jet ski e atropela"), ("fa_geiser", "Gêiser", "splash", "um jato de água sobe do chão e joga para o alto"), ("fa_linha", "Linha do Kite", "wind", "prende de longe e puxa")],
  {"perto": [2, 1, 2, 1], "meio": [2, 4, 2, 1], "longe": [0, 4, 0]}, ("Levado pelo Vento", "levado_vento", "Baleia do Oceano", "baleia_oceano")),
"ze": ([("ze_pregos", "Rajada de Pregos", "spark", "três pregos, um atrás do outro"), ("ze_marretada", "Marretada Dupla", "rock", "duas marretadas pesadas"), ("ze_carrinho", "Carrinho de Mão", "rock", "vem dentro do carrinho e atropela"), ("ze_tabua", "Tábua Solta", "rock", "a tábua do chão levanta e joga para o alto"), ("ze_trena", "Trena", "spark", "prende de longe e puxa")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Casa em Obra", "casa_obra", "Bola de Demolição", "bola_demolicao")),
"jurema": ([("ju_sombrinha", "Sombrinha Girante", "star", "a sombrinha vai girando e volta"), ("ju_triangulo", "Triângulo do Forró", "note", "duas batidas com o triângulo"), ("ju_poeira", "Poeira do Sertão", "wind", "vem no redemoinho e atropela"), ("ju_cacto", "Mandacaru", "star", "um mandacaru sobe do chão e joga para o alto"), ("ju_ole", "Olé da Jurema", "star", "espera o golpe no lenço e responde")],
  {"perto": [2, 1, 3, 1], "meio": [2, 3, 1], "longe": [0, 3]}, ("Noite de São João", "sao_joao", "Sanfona Gigante", "sanfona_gigante")),
"leo": ([("le_lua", "Meia-Lua Cortante", "slash", "uma lua que cresce no caminho"), ("le_garras", "Garras do Lobo", "slash", "duas garradas rápidas"), ("le_lobo", "Lobo Fantasma", "slash", "vem montado no lobo e atropela"), ("le_boca", "Mordida do Chão", "slash", "uma boca de lobo sobe do chão e joga para o alto"), ("le_corrente", "Corrente da Alcateia", "slash", "prende de longe e puxa")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Lobo Gigante", "lobo_gigante", "Lua no Chão", "lua_chao")),
"jaguar": ([("ja_abacaxi", "Abacaxi Bravo", "leaf", "um abacaxi vai quicando"), ("ja_cipo", "Cipó Duplo", "leaf", "duas chicotadas de cipó"), ("ja_tronco", "Tronco Rolante", "rock", "vem em cima do tronco e atropela"), ("ja_raiz", "Raiz Viva", "rock", "as raízes sobem do chão e jogam para o alto"), ("ja_planta", "Planta Faminta", "leaf", "morde de longe e puxa")],
  {"perto": [2, 1, 2, 1], "meio": [2, 4, 2, 1], "longe": [0, 4, 0]}, ("Templo do Jaguar", "templo_jaguar", "Cachoeira da Mata", "cachoeira_mata")),
"pantera": ([("pa_bambole", "Bambolê Girante", "heart", "o bambolê vai girando e volta"), ("pa_fita", "Fita Carmim", "heart", "duas chicotadas com a fita"), ("pa_moto", "Moto da Pantera", "fire", "vem de moto e atropela"), ("pa_rosa", "Rosa de Espinhos", "heart", "uma rosa sobe do chão e joga para o alto"), ("pa_espelho", "Espelho Meu", "heart", "espera o golpe no espelho e responde")],
  {"perto": [2, 1, 2, 1], "meio": [2, 1, 2], "longe": [0, 0, 3]}, ("Passarela", "passarela", "Presente Surpresa", "presente_surpresa")),
"puma": ([("pu_flecha", "Flecha da Caçadora", "spark", "uma flecha muito rápida"), ("pu_bastao", "Bastão da Montanha", "slash", "duas pancadas de bastão"), ("pu_prancha", "Descida na Neve", "gelo", "vem de prancha de neve e atropela"), ("pu_gelo", "Pico de Gelo", "gelo", "o gelo sobe do chão e joga para o alto"), ("pu_bolas", "Boleadeira", "star", "enrosca de longe e puxa")],
  {"perto": [1, 2, 3], "meio": [2, 3, 4, 1], "longe": [0, 3, 4]}, ("Bola de Neve", "bola_neve", "Rede da Caçadora", "rede_cacadora")),
}
def liga(i):
    spc, cpu, u = K[i]; p = f"scripts/lutadores/{i}.gd"; s = open(p).read(); ids = [x[0] for x in spc]
    s = re.sub(r'\n\t"(cmds|cpu_cmds|ults)": [^\n]*', "", s); s = re.sub(r'\n\t+## (poderes de comando|três supremos pela direção)[^\n]*', "", s)
    s = re.sub(r'\n\t\t"(pd_\w+|%s)": \{"name"[^\n]*' % "|".join(ids), "", s); s = re.sub(r'\n\t\t(?=\n)', "", s); s = s.replace('"dmg_mul": 1.15}},\n\t"sig"', '"dmg_mul": 1.15},\n\t},\n\t"sig"')
    s = re.sub(r'\n\t"spc": \{\s*\},?(?=\n)', "", s)
    lin = "".join(f'\t\t"{k}": {{"name": "{n}", "fx": "{fx}", "cmd": "{CMD[j]}", "desc": "{d}"}},\n' for j, (k, n, fx, d) in enumerate(spc))
    if '\n\t"spc": {\n' in s: s = s.replace('\n\t"spc": {\n', '\n\t"spc": {\n' + lin, 1)
    else: assert '\n\t"sig": {' in s; s = s.replace('\n\t"sig": {', '\n\t"spc": {\n' + lin + '\t},\n\t"sig": {', 1)
    cab = f'\t## poderes de comando próprios (scripts/fichas/{i}.gd; nomes em tools/ficha_kit.py). Os de sempre continuam nos mesmos botões\n\t"cmds": {json.dumps(dict(zip(BOTOES, ids)))},\n\t"cpu_cmds": {json.dumps({k: [ids[x] for x in v] for k, v in cpu.items()})},\n\t## três supremos pela direção (mesmo dano): ULT = o de sempre\n\t"ults": {{"frente": {{"name": "{u[0]}", "cena": "{u[1]}"}}, "tras": {{"name": "{u[2]}", "cena": "{u[3]}"}}}},\n'
    assert s.count("const KIT := {\n") == 1; s = s.replace("const KIT := {\n", "const KIT := {\n" + cab); assert "pd_" + i not in s and "<<<<" not in s, i; open(p, "w").write(s)
if __name__ == "__main__":
    for i in sys.argv[1:] or K: liga(i)
    print("ok")
