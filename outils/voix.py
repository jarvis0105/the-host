# Les dialogues du jeu : une bande par personnage et par langue (modeles/effets/dit_<qui>_<langue>.ogg), et la table des
# répliques à coller dans Config.luau (CONFIG.Dits). Une seule bande par personnage : Roblox limite le nombre de sons envoyés par mois.
# MODELE_VOIX=<modèle de synthèse> WHISPER=<dossier> KOKORO=<dossier> python3 outils/voix.py [cerf_fr guide_en …]
# Les prises sont gardées dans CACHE (défaut : /tmp/voix) : seule une réplique changée est refaite.
import base64, difflib, hashlib, json, os, pathlib, re, subprocess, sys, time, urllib.request, wave
import numpy as np
ICI = pathlib.Path(__file__).resolve().parent.parent
CACHE = pathlib.Path(os.environ.get("CACHE", "/tmp/voix")); CACHE.mkdir(parents=True, exist_ok=True)
VIDE = .6  # secondes de silence entre deux répliques
F = {  # le traitement : la voix du chasseur traîne dans une grande pièce vide, celle d'un copain est nue
    "cerf": "asetrate=24000*0.84,aresample=44100,atempo=1.06,bass=g=5:f=110,aecho=0.8:0.5:70|190:0.28|0.16,acompressor=threshold=-20dB:ratio=3",
    "bouffon": "aresample=44100,vibrato=f=5:d=0.12,aecho=0.8:0.6:55|140|260:0.3|0.2|0.12,treble=g=2",
    "creature": "asetrate=24000*0.93,aresample=44100,highpass=f=140,aecho=0.8:0.55:90|230:0.3|0.18",
    "copain": "aresample=44100,highpass=f=110,acompressor=threshold=-20dB:ratio=3",
    "guide": "aresample=44100,highpass=f=80,acompressor=threshold=-20dB:ratio=2.5",
}
COPAIN = {
    "debut": [("On prend ce qu'on peut, et on tient.", "We grab what we can, and we hold on."), ("Restons pas groupés.", "Let's not stick together.")],
    "vision": [("Il sait où on est. Bouge !", "He knows where we are. Move!"), ("Il nous a vus. Change de pièce !", "He saw us. Switch rooms!")],
    "vu": [("Il m'a vu !", "He saw me!"), ("Il est là, il est là !", "He's here, he's here!"), ("Cours !", "Run!")],
    "seme": [("C'est bon… je crois qu'il est parti.", "Okay… I think he's gone."), ("Respire. Respire.", "Breathe. Just breathe.")],
    "pres": [("Chut… il est tout près.", "Shh… he's really close."), ("Tu entends ça ?", "Do you hear that?")],
    "pris": [("Il l'a eu…", "He got them…"), ("Oh non. Non, non, non.", "Oh no. No, no, no.")],
    "releve": [("Je suis encore là.", "I'm still here."), ("Plus jamais ça.", "Never again.")],
    "fin": [("C'est bientôt l'aube. Tiens bon !", "It's almost dawn. Hang on!")],
    "craque": [("Ça craque ici. Faut que je bouge.", "It's creaking here. I have to move.")],
    "air": [("J'étouffe là-dedans…", "I can't breathe in there…")],
    "usee": [("Non. Il connaît cette cachette.", "No. He knows this hiding spot.")],
    "butin": [("Ça, je garde.", "I'm keeping this."), ("Joli.", "Nice.")],
    "calme": [("J'aime pas cette maison.", "I don't like this house."), ("On n'aurait jamais dû entrer.", "We should never have come in."), ("T'as entendu ?", "Did you hear that?"), ("C'est trop calme.", "It's too quiet.")],
}
GUIDE = {
    "t_bienvenue": [("Bienvenue. Une maison, un chasseur, et toute la nuit devant toi. Viens, je te montre le hall.", "Welcome. One house, one hunter, and the whole night ahead. Come on, let me show you the hall.")],
    "t_vote": [("Ici, tu votes pour un lieu. Le plus demandé gagne.", "Here, you vote for a place. The most wanted one wins.")],
    "t_bourse": [("Tes pièces. Tu en gagnes en tenant le plus longtemps possible, et en volant.", "Your coins. You earn them by holding out as long as you can, and by stealing.")],
    "t_quetes": [("Ouvre les quêtes.", "Open the quests.")],
    "t_taches": [("Cinq tâches par jour. Dès qu'une est finie, viens l'encaisser ici.", "Five tasks a day. When one is done, come and cash it in here.")],
    "t_boutique": [("Voilà la boutique. Tenues, émotes, compagnons.", "This is the shop. Outfits, emotes, companions.")],
    "t_croix": [("Cette croix ferme la fenêtre. À toi.", "This cross closes the window. Go ahead.")],
    "t_role": [("Un tirage désigne le chasseur. Ta chance est écrite ici.", "A draw picks the hunter. Your odds are written here.")],
    "t_but": [("Une fois dans la maison, tiens jusqu'à zéro. S'il te touche, tu es pris.", "Once you're in the house, last until zero. If he touches you, you're caught.")],
    "t_vision": [("Toutes les trente secondes, il voit où vous étiez. Alors ne reste jamais en place.", "Every thirty seconds, he sees where you were. So never stay in one place.")],
    "t_roue": [("Marche jusqu'à la roue. Un tour gratuit par heure.", "Walk to the wheel. One free spin every hour.")],
    "t_pret": [("La partie part toute seule, à la fin du compte à rebours. Bonne nuit.", "The round starts by itself when the countdown ends. Good night.")],
    "commande": [("Cette nuit, montres et coffrets valent triple.", "Tonight, watches and boxes are worth triple.")],
    "longue": [("Cette nuit est plus longue. Une minute de plus à tenir.", "Tonight is longer. One more minute to survive.")],
    "panne": [("Cette nuit, le courant saute souvent.", "Tonight, the power keeps cutting out.")],
    "oreilles": [("Cette nuit, il entend de très loin.", "Tonight, he can hear from very far away.")],
    "videe": [("Cette nuit, la maison est presque vide. Le peu qui reste vaut cher.", "Tonight, the house is almost empty. What little is left is worth a lot.")],
    "presse": [("Cette nuit, il n'attendra pas longtemps.", "Tonight, he won't wait long.")],
}
QUI = {  # voix, consigne de jeu, traitement, répliques
    "cerf": ("Algenib", "in a very low, slow, half whispered voice, like a huge ancient beast holding back its rage", "cerf", {
        "vision": [("Je vous sens, maintenant.", "I can smell you now."), ("Là. Vous étiez là.", "There. You were there."), ("Je sais où vous étiez.", "I know where you were.")],
        "vu": [("Te voilà.", "There you are."), ("Cours. Cours encore.", "Run. Keep running."), ("Reste là.", "Stay there.")],
        "perdu": [("Où es-tu passé…", "Where did you go…"), ("Je vais attendre.", "I will wait."), ("Tu ne retiendras pas ton souffle toute la nuit.", "You can't hold your breath all night.")],
        "rode": [("Sors de chez moi.", "Get out of my house."), ("Il en manque un.", "One is missing."), ("Je n'ai jamais dormi.", "I have never slept."), ("Quelqu'un respire, ici.", "Someone is breathing in here."), ("J'ai compté les portes.", "I counted the doors."), ("Vous sentez la peur.", "You smell of fear.")],
        "fin": [("Le jour ne se lèvera pas.", "The sun will not rise.")]}),
    "bouffon": ("Puck", "in a soft, slow, smiling sing-song voice, like an insane court jester who turns cold at the end of each line", "bouffon", {
        "vision": [("Le public est placé.", "The audience is seated."), ("Je vous ai vus, au premier rang.", "I saw you, in the front row."), ("Trois petits pas… et je sais.", "Three little steps… and I know.")],
        "vu": [("Ah ! Un volontaire.", "Ah! A volunteer."), ("Regarde-moi.", "Look at me."), ("Applaudis.", "Clap.")],
        "perdu": [("Caché ? J'adore ce jeu.", "Hiding? I love this game."), ("Tu ris tout bas. Je t'entends.", "You're giggling. I can hear you."), ("Le rideau ne tombe jamais.", "The curtain never falls.")],
        "rode": [("Tu ne ris pas ?", "You're not laughing?"), ("Encore une fois.", "One more time."), ("Un… deux… trois…", "One… two… three…"), ("On a commencé sans toi.", "We started without you."), ("Le roi n'a pas ri. Regarde-le.", "The king didn't laugh. Look at him."), ("Mes grelots se taisent quand je veux.", "My bells go quiet when I want.")],
        "fin": [("Dernier acte.", "Final act.")]}),
    "creature": ("Enceladus", "in a broken, trembling, desperate whisper, close to tears", "creature", {
        "vision": [("", "I saw you. I'm sorry."), ("", "You were right there."), ("", "I always know.")],
        "vu": [("", "Please, don't run."), ("", "Don't look at me."), ("", "Stay. Please, stay.")],
        "perdu": [("", "Where did you go?"), ("", "Don't leave me here."), ("", "I can hear your heart.")],
        "rode": [("", "Is it five o'clock yet?"), ("", "I had a desk here."), ("", "It wasn't me."), ("", "I can't stop."), ("", "Nobody came for me."), ("", "The lights never go off.")],
        "fin": [("", "It's almost over. It's never over.")]}),
    "copain1": ("Leda", "in a hushed, urgent, scared voice, out of breath, like a young woman hiding from a monster", "copain", COPAIN),
    "copain2": ("Fenrir", "in a hushed, urgent, scared voice, out of breath, like a young man hiding from a monster", "copain", COPAIN),
    "guide": ("libre", {"fr": "ff_siwis", "en": "bf_emma"}, "guide", GUIDE),
}
MODELES = os.environ.get("MODELE_VOIX", "").split(",")
def demander(voix, consigne):
    corps = {"contents": [{"parts": [{"text": consigne}]}], "generationConfig": {"responseModalities": ["AUDIO"], "speechConfig": {"voiceConfig": {"prebuiltVoiceConfig": {"voiceName": voix}}}}}
    for essai in range(12):
        for m in MODELES:
            try:
                r = urllib.request.Request(f"https://generativelanguage.googleapis.com/v1beta/models/{m}:generateContent", json.dumps(corps).encode(), {"content-type": "application/json", "x-goog-api-key": "x"})
                q = json.load(urllib.request.urlopen(r, timeout=75))["candidates"][0]["content"]["parts"][0]["inlineData"]
                return base64.b64decode(q["data"]), int((re.search(r"rate=(\d+)", q["mimeType"]) or [0, 24000])[1])
            except Exception as e:
                print(m, e, getattr(e, "read", lambda: b"")()[120:420], file=sys.stderr, flush=True)
        time.sleep(22)
    raise SystemExit("plus de voix aujourd'hui")
def morceaux(f):  # la prise, coupée à chaque silence
    with wave.open(str(f)) as w: r, x = w.getframerate(), np.frombuffer(w.readframes(w.getnframes()), np.int16) / 32768
    pas = r // 50
    e = np.array([np.sqrt((x[i:i + pas] ** 2).mean()) for i in range(0, len(x) - pas, pas)])
    fort, L, i = e > np.percentile(e, 90) * .035, [], 0
    while i < len(e):
        if not fort[i]: i += 1; continue
        j = i
        while j < len(e) and fort[j:j + 16].any(): j += 1
        if j - i > 6: L.append((max(i / 50 - .05, 0), min(j / 50 + .05, len(x) / r)))
        i = j + 1
    return L
oreilles = {}
def ecouter(f, L, langue):  # ce qu'on entend dans chaque morceau : Whisper, sur place (dossier WHISPER, paquet sherpa-onnx)
    if langue not in oreilles:
        import sherpa_onnx
        d = os.environ["WHISPER"] + "/small-"
        oreilles[langue] = sherpa_onnx.OfflineRecognizer.from_whisper(encoder=d + "encoder.int8.onnx", decoder=d + "decoder.int8.onnx", tokens=d + "tokens.txt", language=langue, num_threads=4)
    dits = []
    for a, b in L:
        x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-ss", str(a), "-to", str(b), "-af", "apad=pad_dur=0.6", "-ar", "16000", "-ac", "1", "-f", "f32le", "-"], capture_output=True, check=True).stdout, np.float32)
        o = oreilles[langue].create_stream(); o.accept_waveform(16000, x); oreilles[langue].decode_stream(o); dits.append(o.result.text)
    return dits
def nu(t): return re.sub(r"[^a-z0-9àâçéèêëîïôûùüœ]+", " ", str(t).lower()).strip()
def decouper(f, voulu, langue):  # chaque réplique : les morceaux qui se suivent et lui ressemblent le plus. La consigne, parfois lue à voix haute, ne ressemble à rien. None pour celles qui manquent
    L, memoire = morceaux(f), f.with_suffix(".json")
    if not memoire.exists(): memoire.write_text(json.dumps(ecouter(f, L, langue)))
    dit, m, n = [nu(t) for t in json.loads(memoire.read_text())], len(L), len(voulu)
    def note(k, i, j):
        if L[j - 1][1] - L[i][0] > 1.8 + .13 * len(voulu[k]): return 0  # trop long : la consigne est collée devant
        return difflib.SequenceMatcher(None, nu(voulu[k]).replace(" ", ""), "".join(dit[i:j]).replace(" ", "")).ratio()
    mieux = [[(0, None)] * (m + 1) for _ in range(n + 1)]
    for k in range(1, n + 1):
        for j in range(m + 1):
            c = [(mieux[k - 1][j][0], (j, 0))]
            if j: c.append((mieux[k][j - 1][0], (-1, 0)))
            for i in range(max(0, j - 5), j):
                q = note(k - 1, i, j)
                if q > .55: c.append((mieux[k - 1][i][0] + q, (i, j)))
            mieux[k][j] = max(c, key=lambda z: z[0])
    sortie, k, j = [None] * n, n, m
    while k:
        i, fin = mieux[k][j][1]
        if i < 0: j -= 1; continue
        if fin: sortie[k - 1] = (L[i][0], L[fin - 1][1])
        j, k = i, k - 1
    return sortie
def libre(voix, langue, textes):  # Kokoro (licence Apache), sur place et sans quota : dossier KOKORO avec k.onnx et voices.bin, `pip install kokoro-onnx`
    from kokoro_onnx import Kokoro
    k, sorties = Kokoro(os.environ["KOKORO"] + "/k.onnx", os.environ["KOKORO"] + "/voices.bin"), {}
    for t in textes:
        x, taux = k.create(t, voice=voix[langue], speed=.96, lang="fr-fr" if langue == "fr" else "en-gb")
        f = CACHE / ("k" + hashlib.sha1((voix[langue] + t).encode()).hexdigest()[:16] + ".wav")
        with wave.open(str(f), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(taux); w.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())
        sorties[t] = f
    return sorties
def prises(voix, jeu, langue, textes):  # huit répliques par demande : la synthèse est comptée à la demande. Ce qui a été mal dit est redemandé
    faites = {}
    if voix == "libre": return libre(jeu, langue, textes)
    for tour in range(1 if os.environ.get("PARTIEL") else 8):  # PARTIEL=1 : avec ce qu'on a déjà, sans rien redemander
        reste = [t for t in dict.fromkeys(textes) if t not in faites]
        pas = 8 if tour == 0 else 3  # la première fois par huit ; ce qui manque, par trois
        for i in range(0, len(reste), pas):
            lot = reste[i:i + pas]
            cle = CACHE / ("b" + hashlib.sha1("|".join((voix, jeu, langue, *lot)).encode()).hexdigest()[:16])
            brut = cle.with_suffix(".wav")
            if not brut.exists() and (os.environ.get("PARTIEL") or tour == 0 and os.environ.get("PETIT")): continue
            if not brut.exists():
                octets, taux = demander(voix, f"Say {jeu}{', with a long pause between the lines' if len(lot) > 1 else ''}:\n\n" + "\n\n\n".join(lot))
                if octets[:4] == b"RIFF": brut.write_bytes(octets)
                else:
                    with wave.open(str(brut), "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(taux); w.writeframes(octets)
            trouve = decouper(brut, lot, langue)
            la = [k for k, q in enumerate(trouve) if q]
            if la:  # seconde écoute, réplique par réplique
                vu = brut.with_suffix(".vu")
                if not vu.exists(): vu.write_text(json.dumps(ecouter(brut, [trouve[k] for k in la], langue)))
                for k, t in zip(la, json.loads(vu.read_text())):
                    if difflib.SequenceMatcher(None, nu(lot[k]).replace(" ", ""), nu(t).replace(" ", "")).ratio() < .62: trouve[k] = None
            for n, (t, q) in enumerate(zip(lot, trouve)):
                if q:
                    f = cle.with_name(f"{cle.name}_{n}.wav")
                    subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", brut, "-ss", str(q[0]), "-to", str(q[1]), f], check=True); faites[t] = f
                else: print("à refaire :", t, file=sys.stderr, flush=True)
            if not any(trouve) and not os.environ.get("PARTIEL"): [brut.with_suffix(x).unlink(missing_ok=True) for x in (".wav", ".json", ".vu")]
    return faites
def duree(f): return float(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(f)]))
def bande(nom):
    qui, langue = nom.rsplit("_", 1)
    voix, jeu, effet, texte = QUI[qui]
    liste = [(k, t[langue == "en"]) for k, ts in texte.items() for t in ts]
    faites = prises(voix, jeu, langue, [t for _, t in liste])
    vides = [k for k in texte if not any(t[langue == "en"] in faites for t in texte[k])]
    print(nom, len(faites), "sur", len(liste), "; situations sans voix :", vides, file=sys.stderr, flush=True)
    liste = [q for q in liste if q[1] in faites]
    sons = [faites[t] for _, t in liste]
    a, places, morceaux, d = 0.15, {}, [], CACHE / nom; d.mkdir(exist_ok=True)
    for i, ((k, _), f) in enumerate(zip(liste, sons)):
        s = d / f"{i}.wav"  # silences coupés aux deux bouts, une queue pour l'écho, même force partout
        coupe = "silenceremove=start_periods=1:start_threshold=-42dB"
        subprocess.run(["ffmpeg", "-y", "-v", "error", "-i", f, "-af", f"aresample=24000,{coupe},areverse,{coupe},areverse,apad=pad_dur=0.45,{F[effet]},loudnorm=I=-17:TP=-1.5,aresample=44100", "-ac", "1", s], check=True)
        n = duree(s); places.setdefault(k, []).append((round(a, 2), round(n, 2))); a += n + VIDE; morceaux.append(s)
    entrees = [x for s in morceaux for x in ("-i", str(s))]
    filtre = "".join(f"[{i}]adelay={int(p[0] * 1000)}[x{i}];" for i, p in enumerate(p for v in places.values() for p in v))
    # places suit l'ordre de `liste` : les répliques d'une même clé y sont groupées
    subprocess.run(["ffmpeg", "-y", "-v", "error", *entrees, "-filter_complex", filtre + "".join(f"[x{i}]" for i in range(len(morceaux))) + f"amix=inputs={len(morceaux)}:normalize=0", "-ac", "1", "-c:a", "libvorbis", "-q:a", "4", ICI / f"modeles/effets/dit_{nom}.ogg"], check=True)
    return "\t%s = { id = 0, %s }," % (nom, ", ".join("%s = { %s }" % (k, ", ".join("{ %g, %g }" % p for p in v)) for k, v in places.items())), a
if __name__ == "__main__":
    noms = sys.argv[1:] or [f"{q}_{l}" for q in QUI for l in ("fr", "en") if (q, l) != ("creature", "fr")]
    for n in noms:
        ligne, a = bande(n); print(ligne, flush=True); print(n, round(a), "s", file=sys.stderr, flush=True)
