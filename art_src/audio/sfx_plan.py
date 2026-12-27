"""Efeitos sonoros do Everwild (2026-12-24): escreve sfx.json para o soundpass.

Uso, na raiz do projeto:
  python art_src/audio/sfx_plan.py
  python .claude/skills/soundpass/scripts/soundpass.py pack art_src/audio/sfx.json
  node art_src/audio/export.mjs
(o ultimo leva os .wav para assets/audio; out/_preview/sfx/preview.html toca todos)

Dois tipos de som: `arch` usa um modelo do soundpass na paleta "cozy" (mesmo tom
e mesma sala para tudo); `rec` descreve as camadas a mao (passos, pancadas,
agua...). Cada variante sai com altura, brilho e duracao um pouco diferentes,
para o mesmo golpe nunca soar identico duas vezes seguidas.
"""
import copy
import json
import random
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOUNDS = []


def arch(name, model, variants=1, **tweak):
    entry = {"id": name, "archetype": model, "variants": variants}
    if tweak:
        entry["tweak"] = tweak
    SOUNDS.append(entry)


def env(attack, decay, curve=2.5, hold=0.0):
    return {"attack": attack, "hold": hold, "decay": decay, "curve": curve}


def noise(kind, cut, attack, decay, gain=1.0, to=None, q=0.8, color="pink", start=0.0, curve=2.5, hold=0.0):
    f = {"type": kind, "cutoff": cut, "q": q}
    if to:
        f["cutoff_end"] = to
    return {"wave": "noise", "color": color, "filter": f, "env": env(attack, decay, curve, hold), "gain": gain, "start": start}


def tone(freq, decay, gain=1.0, to=None, wave="sine", attack=0.002, start=0.0, curve=2.5, hold=0.0, **more):
    layer = {"wave": wave, "freq": freq, "env": env(attack, decay, curve, hold), "gain": gain, "start": start}
    if to:
        layer["freq_end"] = to
    layer.update(more)
    return layer


def bell(freq, decay, gain=1.0, start=0.0, ratio=3.0, index=1.4):
    return tone(freq, decay, gain, wave="fm", start=start, fm={"ratio": ratio, "index": index, "index_end": 0.1})


NOTES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def hz(note):
    if not isinstance(note, str):
        return float(note)
    semis = NOTES[note[0]] + (1 if "#" in note else 0) - (1 if "b" in note else 0)
    return 440.0 * 2 ** ((semis - 9 + (int(note[-1]) - 4) * 12) / 12)


def rec(name, layers, loud, variants=1, room=0.1, spread=1.0, size=0.3, **fx):
    """`spread` 0 = todas as variantes iguais; 1 = ate' 1 semitom para cada lado."""
    for v in range(variants):
        rng = random.Random("%s/%d" % (name, v))
        pitch = 2 ** (rng.uniform(-1, 1) * spread / 12) if variants > 1 else 1.0
        bright = 1 + rng.uniform(-0.16, 0.16) * spread if variants > 1 else 1.0
        length = 1 + rng.uniform(-0.12, 0.12) * spread if variants > 1 else 1.0
        out = copy.deepcopy(layers)
        for layer in out:
            if "freq" in layer:
                layer["freq"] = hz(layer["freq"]) * pitch
            if "freq_end" in layer:
                layer["freq_end"] = hz(layer["freq_end"]) * pitch
            for key in ("cutoff", "cutoff_end"):
                if key in layer.get("filter", {}):
                    layer["filter"][key] *= bright * pitch
            layer["env"]["decay"] *= length
        effects = dict(fx)
        if room:
            effects["reverb"] = {"size": size, "mix": room, "damp": 0.55}
        SOUNDS.append({"id": "%s_%d" % (name, v + 1), "recipe": {"layers": out, "fx": effects, "loudness": loud}})


# ------------------------------------------------------------------ passos
# Sempre duas batidas: o calcanhar (grave) e o raspar da sola logo depois.
rec("step_grass", [noise("bp", 2300, 0.006, 0.07, to=1300, q=0.7), noise("bp", 3600, 0.004, 0.045, 0.45, start=0.035), tone(95, 0.04, 0.35, to=65)], -26, 4, 0.04)
rec("step_dirt", [noise("lp", 900, 0.002, 0.06, to=350), noise("bp", 2200, 0.003, 0.035, 0.35, start=0.03), tone(105, 0.05, 0.7, to=62)], -24, 4, 0.05)
rec("step_wood", [tone(190, 0.055, 0.9, to=135), tone(410, 0.03, 0.35, wave="triangle"), noise("bp", 1100, 0.001, 0.03, 0.6)], -24, 4, 0.12)
rec("step_stone", [noise("bp", 2600, 0.001, 0.028, 0.9, q=1.4), tone(310, 0.03, 0.45, to=220, wave="triangle"), noise("hp", 4500, 0.002, 0.02, 0.25, start=0.025)], -25, 4, 0.14)
rec("step_sand", [noise("bp", 1500, 0.012, 0.1, to=800, q=0.6), noise("hp", 4200, 0.015, 0.06, 0.25, start=0.02)], -25, 4, 0.02)
rec("step_water", [noise("bp", 1200, 0.004, 0.1, to=600, q=1.0), tone(420, 0.07, 0.4, to=820, start=0.03), tone(620, 0.05, 0.25, to=1100, start=0.07)], -24, 3, 0.08)

# -------------------------------------------------------------- ferramentas
rec("swing", [noise("bp", 700, 0.06, 0.1, to=2400, q=1.6, curve=1.8)], -27, 3, 0.04)
rec("axe_hit", [tone(165, 0.1, 1.0, to=88), tone(520, 0.045, 0.5, to=390, wave="triangle"), noise("bp", 1700, 0.001, 0.05, 0.9, q=1.0), noise("hp", 3800, 0.001, 0.02, 0.35)], -18, 4, 0.12, drive=0.15)
rec("tree_fall", [noise("bp", 1500, 0.01, 0.35, 0.6, to=500, q=1.5), noise("bp", 900, 0.004, 0.09, 0.9, start=0.12, q=2), noise("bp", 3000, 0.12, 0.5, 0.45, to=1500, start=0.25), tone(120, 0.3, 1.0, to=48, start=0.55), noise("lp", 700, 0.002, 0.28, 0.9, start=0.55)], -17, 2, 0.18, 0.7)
rec("pick_hit", [tone(1480, 0.09, 0.35, wave="fm", fm={"ratio": 2.76, "index": 2.0, "index_end": 0.1}), noise("bp", 2900, 0.001, 0.04, 0.9, q=1.1), tone(230, 0.07, 0.8, to=120)], -18, 4, 0.13)
rec("pick_clank", [tone(1180, 0.32, 0.6, wave="fm", fm={"ratio": 2.76, "index": 3.2, "index_end": 0.1}), tone(1870, 0.2, 0.3, wave="fm", fm={"ratio": 1.41, "index": 2, "index_end": 0.1}), noise("hp", 3500, 0.001, 0.03, 0.5), tone(150, 0.08, 0.7, to=90)], -17, 3, 0.2)
rec("rock_break", [noise("lp", 2600, 0.001, 0.2, 1.0, to=500), tone(140, 0.16, 0.9, to=55), noise("bp", 2100, 0.001, 0.04, 0.6, start=0.09, q=2), noise("bp", 1500, 0.001, 0.05, 0.5, start=0.17, q=2), noise("bp", 2500, 0.001, 0.03, 0.35, start=0.26, q=2)], -16, 3, 0.14, drive=0.15)
rec("hoe", [noise("lp", 1300, 0.002, 0.09, 1.0, to=350), tone(130, 0.07, 0.8, to=70), noise("bp", 2400, 0.01, 0.09, 0.4, start=0.05, q=0.8)], -20, 3, 0.05)
rec("sickle", [noise("bp", 1900, 0.03, 0.09, to=5200, q=1.8, curve=1.8), noise("bp", 3800, 0.004, 0.06, 0.6, start=0.08)], -23, 3, 0.05)
rec("water", [noise("bp", 1900, 0.05, 0.4, 0.8, to=1200, q=0.8, curve=1.5), tone(640, 0.05, 0.22, to=1150, start=0.06), tone(520, 0.05, 0.2, to=980, start=0.17), tone(720, 0.05, 0.18, to=1280, start=0.29), tone(580, 0.05, 0.14, to=1050, start=0.4)], -23, 3, 0.1)
rec("fill", [noise("bp", 700, 0.05, 0.5, 0.7, to=1900, q=1.4, curve=1.2), tone(300, 0.08, 0.3, to=520, start=0.05), tone(380, 0.08, 0.3, to=660, start=0.18), tone(480, 0.08, 0.3, to=840, start=0.31), tone(600, 0.09, 0.3, to=1050, start=0.44)], -21, 1, 0.15)
rec("plant", [noise("lp", 1100, 0.004, 0.07, 0.8, to=400), tone(330, 0.06, 0.5, to=440, start=0.04), noise("bp", 2600, 0.004, 0.05, 0.3, start=0.07)], -23, 3, 0.05)
rec("harvest", [noise("bp", 2800, 0.004, 0.06, 0.6, to=1600), tone(390, 0.09, 0.8, to=780, start=0.035, attack=0.004), bell("C6", 0.16, 0.25, start=0.08)], -20, 4, 0.1, 0.8)

# ------------------------------------------------------------ itens e moedas
rec("pickup", [tone(520, 0.07, 0.8, to=880, attack=0.003), bell("F6", 0.1, 0.2, start=0.035)], -24, 4, 0.06, 0.9)
arch("coin", "coin", 3, gain_db=-3)
arch("buy", "purchase", 1, gain_db=-2, brightness=0.6, pitch=-4)
rec("eat", [noise("bp", 1700, 0.002, 0.05, 1.0, q=1.6), noise("bp", 1400, 0.002, 0.05, 0.9, start=0.13, q=1.6), noise("bp", 1900, 0.002, 0.04, 0.7, start=0.25, q=1.6), tone(210, 0.09, 0.5, to=130, start=0.37)], -22, 2, 0.04)
rec("craft", [tone(240, 0.05, 0.9, to=160), noise("bp", 1500, 0.001, 0.03, 0.7), tone(250, 0.05, 0.9, to=170, start=0.13), noise("bp", 1600, 0.001, 0.03, 0.7, start=0.13), bell("F5", 0.25, 0.4, start=0.28), bell("C6", 0.35, 0.4, start=0.36)], -19, 1, 0.16)
rec("cook", [noise("hp", 3200, 0.05, 0.55, 0.55, curve=1.3, color="white"), noise("bp", 1200, 0.02, 0.3, 0.4), bell("A5", 0.25, 0.4, start=0.5), bell("D6", 0.4, 0.4, start=0.6)], -21, 1, 0.14)
arch("place", "place", 3)
rec("lift", [noise("bp", 900, 0.01, 0.06, 0.6), tone(260, 0.08, 0.8, to=390, start=0.02)], -23, 2, 0.08)
arch("upgrade", "unlock", 1)
arch("achievement", "powerup", 1, pitch=-5, gain_db=-1)
arch("soul", "gem", 1, pitch=-2)

# ------------------------------------------------------------------- pesca
rec("cast", [noise("bp", 900, 0.05, 0.12, 0.8, to=3000, q=1.8, curve=1.6), noise("bp", 1400, 0.002, 0.08, 0.6, start=0.42, to=700), tone(420, 0.06, 0.4, to=900, start=0.45)], -23, 2, 0.1)
rec("bite", [noise("bp", 1100, 0.002, 0.12, 0.8, to=500), tone(330, 0.08, 0.6, to=700, start=0.02), bell("C6", 0.1, 0.6, start=0.06), bell("C6", 0.14, 0.6, start=0.17)], -17, 1, 0.1)
rec("fish_catch", [noise("bp", 1500, 0.003, 0.25, 0.9, to=600), tone(500, 0.07, 0.4, to=1000, start=0.05), bell("F5", 0.16, 0.5, start=0.14), bell("A5", 0.16, 0.5, start=0.23), bell("C6", 0.4, 0.55, start=0.32)], -18, 1, 0.18)
rec("fish_escape", [noise("bp", 1200, 0.003, 0.16, 0.8, to=500), tone(520, 0.12, 0.5, to=300, start=0.08), tone(390, 0.18, 0.5, to=220, start=0.2)], -21, 1, 0.12)
rec("reel", [noise("bp", 2500, 0.001, 0.015, 0.8, q=3), noise("bp", 2600, 0.001, 0.015, 0.8, q=3, start=0.05), noise("bp", 2700, 0.001, 0.015, 0.8, q=3, start=0.1), noise("bp", 2800, 0.001, 0.015, 0.8, q=3, start=0.15), noise("bp", 1200, 0.004, 0.08, 0.5, start=0.19)], -25, 1, 0.06)

# ------------------------------------------------------------ portas e lugares
rec("door_open", [noise("bp", 1300, 0.001, 0.025, 0.7, q=2), tone(210, 0.16, 0.35, to=290, wave="triangle", start=0.05, attack=0.03), noise("bp", 600, 0.03, 0.14, 0.5, start=0.05), tone(125, 0.09, 0.9, to=80, start=0.27)], -21, 2, 0.16)
rec("chest_open", [noise("bp", 1700, 0.001, 0.025, 0.7, q=2.2), tone(180, 0.2, 0.4, to=310, wave="triangle", start=0.04, attack=0.04), tone(140, 0.08, 0.8, to=100, start=0.26)], -21, 1, 0.14)
rec("chest_close", [tone(300, 0.09, 0.3, to=190, wave="triangle", attack=0.02), tone(130, 0.1, 1.0, to=75, start=0.09), noise("bp", 1300, 0.001, 0.035, 0.6, start=0.09)], -21, 1, 0.12)
rec("travel", [noise("bp", 500, 0.12, 0.25, 0.8, to=1500, q=1.2, curve=1.5)], -28, 1, 0.12)
rec("stairs", [tone(150, 0.05, 0.9, to=100), noise("bp", 2000, 0.001, 0.03, 0.7), tone(140, 0.05, 0.75, to=95, start=0.17), noise("bp", 1900, 0.001, 0.03, 0.55, start=0.17), tone(130, 0.05, 0.6, to=90, start=0.34), noise("bp", 1800, 0.001, 0.03, 0.4, start=0.34)], -23, 1, 0.3, size=0.6)
rec("elevator", [tone(75, 0.9, 0.9, to=95, wave="triangle", attack=0.15, curve=1.2), noise("lp", 500, 0.1, 0.9, 0.6, curve=1.2), bell("F5", 0.4, 0.4, start=0.95)], -21, 1, 0.2)
rec("key", [bell(2300, 0.12, 0.7, ratio=2.76), bell(2900, 0.12, 0.6, start=0.07, ratio=2.76), bell(2600, 0.2, 0.6, start=0.13, ratio=2.76), bell("C6", 0.4, 0.4, start=0.24)], -21, 1, 0.2)
rec("quake", [noise("lp", 220, 0.2, 1.6, 1.0, color="brown", curve=1.4), tone(48, 1.5, 0.8, to=36, attack=0.15, curve=1.4), noise("bp", 700, 0.01, 0.1, 0.25, start=0.4, q=2), noise("bp", 900, 0.01, 0.1, 0.2, start=0.85, q=2)], -15, 1, 0.2, size=0.7)

# ------------------------------------------------------------- dia, sono, missao
rec("sleep", [bell("C6", 0.5, 0.6), bell("A5", 0.5, 0.6, start=0.24), bell("F5", 0.5, 0.6, start=0.48), bell("C5", 1.0, 0.7, start=0.76), tone("F3", 1.2, 0.4, start=0.76, attack=0.08)], -22, 1, 0.3, size=0.6)
rec("morning", [bell("F5", 0.3, 0.6), bell("A5", 0.3, 0.6, start=0.14), bell("C6", 0.3, 0.6, start=0.28), bell("F6", 0.9, 0.6, start=0.42), tone("F4", 0.9, 0.35, start=0.42, attack=0.03), tone("A4", 0.9, 0.3, start=0.42, attack=0.03)], -20, 1, 0.26, size=0.55)
rec("faint", [tone("E5", 0.22, 0.7, to="Eb5"), tone("C5", 0.24, 0.7, start=0.22, to="B4"), tone("A4", 0.3, 0.7, start=0.46, to="G4"), tone("F4", 0.9, 0.8, start=0.76, to="D4"), noise("lp", 500, 0.003, 0.16, 0.8, start=0.8), tone(90, 0.2, 0.9, to=50, start=0.8)], -19, 1, 0.22, size=0.5)
rec("quest", [bell("D5", 0.25, 0.55), bell("F5", 0.25, 0.55, start=0.12), bell("A5", 0.6, 0.6, start=0.24), tone("D4", 0.7, 0.3, start=0.24, attack=0.04)], -21, 1, 0.26, size=0.55)
rec("paper", [noise("bp", 3200, 0.02, 0.1, 0.8, to=4800, q=0.8), noise("bp", 2600, 0.01, 0.12, 0.7, start=0.11, to=3800)], -25, 1, 0.05)
rec("heart_bloom", [tone(58, 0.35, 1.0, to=44), tone(52, 0.4, 0.9, to=40, start=0.32), bell("F5", 0.6, 0.35, start=0.75), bell("A5", 0.6, 0.35, start=0.88), bell("C6", 0.6, 0.35, start=1.01), bell("E6", 0.7, 0.35, start=1.14), bell("G6", 1.5, 0.35, start=1.27), tone("F3", 2.0, 0.4, start=0.75, attack=0.4, curve=1.5), tone("C4", 2.0, 0.35, start=0.75, attack=0.5, curve=1.5), tone("A4", 2.0, 0.25, start=0.9, attack=0.6, curve=1.5)], -17, 1, 0.38, size=0.8)

# --------------------------------------------------------------- telas e fala
arch("ui_click", "ui_click", 2, pitch=-10, brightness=0.6)
arch("ui_select", "ui_hover", 1, gain_db=3)
arch("ui_open", "ui_popup", 1, gain_db=-3)
arch("ui_close", "ui_close", 1, gain_db=-3)
arch("ui_error", "ui_error", 1, gain_db=-1)
rec("voice", [tone(330, 0.045, 1.0, to=300, wave="triangle", attack=0.004), tone(660, 0.03, 0.25, attack=0.004)], -29, 3, 0.03, 1.2)

# ----------------------------------------------------------------- batalha
rec("encounter", [noise("bp", 600, 0.12, 0.2, 0.7, to=3500, q=1.4, curve=1.4), tone("D4", 0.1, 0.6, wave="triangle", start=0.22), tone("F4", 0.1, 0.6, wave="triangle", start=0.31), tone("A4", 0.1, 0.6, wave="triangle", start=0.4), tone("D5", 0.35, 0.7, wave="triangle", start=0.49), tone(73, 0.35, 0.8, start=0.49)], -16, 1, 0.18, drive=0.15)
rec("hit", [tone(190, 0.1, 1.0, to=70), noise("lp", 3200, 0.001, 0.07, 0.9, to=700), noise("hp", 3500, 0.001, 0.02, 0.3)], -16, 4, 0.08, drive=0.2)
rec("hit_strong", [tone(220, 0.22, 1.0, to=48), noise("lp", 5200, 0.001, 0.18, 1.0, to=500), noise("bp", 2300, 0.001, 0.05, 0.6, start=0.06, q=1.4), bell("A5", 0.2, 0.2, start=0.02, ratio=2.76)], -13, 3, 0.14, drive=0.35)
rec("hit_weak", [tone(150, 0.06, 1.0, to=95), noise("lp", 1100, 0.001, 0.045, 0.6)], -21, 2, 0.05)
rec("cast_normal", [noise("bp", 600, 0.05, 0.1, to=2100, q=1.5, curve=1.7)], -21, 2, 0.06)
rec("cast_fire", [noise("lp", 700, 0.06, 0.34, 1.0, to=2600, curve=1.6), noise("bp", 1800, 0.002, 0.03, 0.5, start=0.12, q=2), noise("bp", 2300, 0.002, 0.03, 0.45, start=0.2, q=2), noise("bp", 1500, 0.002, 0.03, 0.4, start=0.27, q=2), tone(95, 0.3, 0.6, to=60, attack=0.04)], -17, 2, 0.12, drive=0.2)
rec("cast_water", [noise("bp", 800, 0.05, 0.32, 0.9, to=2200, q=1.0, curve=1.5), tone(350, 0.08, 0.4, to=800, start=0.05), tone(450, 0.08, 0.4, to=1000, start=0.14), tone(300, 0.09, 0.4, to=720, start=0.23)], -18, 2, 0.16)
rec("cast_grass", [noise("bp", 3000, 0.04, 0.1, 0.8, to=4600, q=1.2), noise("bp", 2500, 0.03, 0.1, 0.7, to=4200, q=1.2, start=0.1), noise("bp", 3400, 0.03, 0.12, 0.6, to=5000, q=1.2, start=0.2), tone(440, 0.18, 0.3, to=660, wave="triangle", start=0.05)], -19, 2, 0.12)
rec("cast_stone", [noise("lp", 420, 0.03, 0.4, 1.0, color="brown", curve=1.6), tone(80, 0.3, 0.9, to=45, attack=0.01), noise("bp", 1400, 0.001, 0.05, 0.5, start=0.1, q=2), noise("bp", 1100, 0.001, 0.05, 0.5, start=0.21, q=2)], -16, 2, 0.12, drive=0.15)
rec("cast_ghost", [tone(420, 0.42, 0.8, to=760, attack=0.09, curve=1.5, vibrato={"rate": 6, "depth": 0.8}), tone(633, 0.36, 0.35, to=1140, attack=0.12, curve=1.5, vibrato={"rate": 7, "depth": 0.9}), noise("bp", 1200, 0.1, 0.3, 0.45, to=3200, q=2.2, curve=1.5)], -19, 2, 0.32)
rec("cast_dark", [tone(170, 0.32, 1.0, to=62, attack=0.03, wave="triangle", curve=1.6), noise("bp", 2600, 0.05, 0.16, 0.8, to=420, q=1.6, curve=1.6), noise("hp", 4200, 0.001, 0.05, 0.4, start=0.15), tone(247, 0.24, 0.3, to=92, start=0.05, curve=1.6)], -17, 2, 0.16, drive=0.25)
arch("guard", "ui_confirm", 1, pitch=-12, gain_db=5)
arch("heal", "heal", 1)
rec("weaken", [tone(520, 0.3, 0.8, to=260, wave="triangle", vibrato={"rate": 14, "depth": 0.7}), noise("bp", 1800, 0.03, 0.25, 0.4, to=600)], -20, 1, 0.14)
rec("lumon_in", [noise("bp", 700, 0.08, 0.12, 0.6, to=2600, q=1.3), bell("A5", 0.2, 0.5, start=0.14), bell("E6", 0.3, 0.4, start=0.2)], -20, 1, 0.16)
rec("lumon_down", [tone(620, 0.55, 0.9, to=130, wave="triangle", vibrato={"rate": 9, "depth": 0.6}), noise("lp", 900, 0.002, 0.14, 0.7, start=0.5), tone(100, 0.14, 0.8, to=55, start=0.5)], -18, 1, 0.14)
rec("flee", [noise("bp", 2400, 0.02, 0.07, 0.8, q=1), noise("bp", 2200, 0.02, 0.07, 0.65, q=1, start=0.1), noise("bp", 2000, 0.02, 0.07, 0.5, q=1, start=0.2), tone(500, 0.3, 0.4, to=900, attack=0.05)], -21, 1, 0.1)
arch("victory", "level_complete", 1, pitch=-2)
arch("defeat", "game_over", 1, gain_db=-2)
arch("level_up", "powerup", 1, pitch=2)
rec("roar", [{"wave": "saw", "freq": 95, "freq_end": 52, "vibrato": {"rate": 23, "depth": 1.6}, "filter": {"type": "lp", "cutoff": 1500, "cutoff_end": 400, "q": 1.2}, "env": env(0.12, 1.2, 1.5), "gain": 1.0}, noise("bp", 700, 0.1, 1.1, 0.8, to=300, q=1.2, curve=1.5), tone(58, 1.2, 0.8, to=36, attack=0.1, curve=1.5)], -13, 1, 0.3, size=0.75, drive=0.4)

if __name__ == "__main__":
    plan = {"palette": "cozy", "out": "out/_preview/sfx", "seed": 7, "sample_rate": 32000, "sounds": SOUNDS}
    (HERE / "sfx.json").write_text(json.dumps(plan, indent=1) + "\n", encoding="utf-8")
    print("%d sons em sfx.json" % len(SOUNDS))
