#!/usr/bin/env python3
"""
LumusOT — Validador AI-DLC
Verifica:
1. Sintaxe Lua (usa luac -p / luacheck se disponíveis, mais checagem léxica/estrutural interna)
2. Storages, Item IDs e Spell IDs/words duplicados
3. Integridade de XMLs em server/data/XML/
4. Auditoria anti-DMCA (zero nomes registrados de terceiros em server/)
"""

import os
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SERVER_DIR = ROOT / "server"
CLIENT_MODS_DIR = ROOT / "client" / "mods"
LUA_DIR = SERVER_DIR / "data" / "scripts" / "lumusot"
XML_DIR = SERVER_DIR / "data" / "XML"

FORBIDDEN_TERMS = [
    "hogwarts",
    "grifinoria",
    "grifinória",
    "sonserina",
    "corvinal",
    "lufa-lufa",
    "olivaras",
    "ollivander",
    "hagrid",
    "madam malkin",
    "pomfrey",
    "beco diagonal",
    "expelliarmus",
    "incendio",
    "stupefy",
    "protego",
    "episkey",
    "diffindo",
    "glacius",
    "ferula",
    "tibia potter",
    "tibia_potter",
    "galeoes",
    "galeões",
    "sicles",
    "nuques",
    "chapeu seletor",
    "chapéu seletor",
]


def strip_lua_strings_and_comments(code: str) -> str:
    """Remove comentários e literais de string para validar equilíbrio de blocos/delimitadores."""
    out = []
    i = 0
    n = len(code)
    while i < n:
        ch = code[i]
        # Comentário de bloco --[[ ... ]]
        if code[i : i + 4] == "--[[":
            end = code.find("]]", i + 4)
            if end == -1:
                raise SyntaxError("Comentário de bloco --[[ não fechado")
            i = end + 2
            out.append(" ")
        # Comentário de linha --
        elif code[i : i + 2] == "--":
            end = code.find("\n", i + 2)
            if end == -1:
                break
            i = end
            out.append("\n")
        # String longa [[ ... ]]
        elif code[i : i + 2] == "[[":
            end = code.find("]]", i + 2)
            if end == -1:
                raise SyntaxError("String longa [[ não fechada")
            i = end + 2
            out.append(" ")
        # String simples ou dupla
        elif ch in ('"', "'"):
            quote = ch
            i += 1
            while i < n:
                if code[i] == "\\":
                    i += 2
                    continue
                if code[i] == quote:
                    i += 1
                    break
                if code[i] == "\n":
                    raise SyntaxError(f"String {quote} não fechada antes de quebra de linha")
                i += 1
            else:
                raise SyntaxError(f"String {quote} não fechada no fim do arquivo")
            out.append(" ")
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def check_lua_balance(path: Path) -> list[str]:
    errors = []
    raw = path.read_text(encoding="utf-8")
    try:
        cleaned = strip_lua_strings_and_comments(raw)
    except SyntaxError as exc:
        return [f"{path.relative_to(ROOT)}: {exc}"]

    # Verificar (), {}, []
    pairs = {"(": ")", "{": "}", "[": "]"}
    stack = []
    for ch in cleaned:
        if ch in pairs:
            stack.append(ch)
        elif ch in pairs.values():
            if not stack or pairs[stack[-1]] != ch:
                errors.append(f"{path.relative_to(ROOT)}: delimitador '{ch}' sem par correspondente")
                break
            stack.pop()
    if stack:
        errors.append(f"{path.relative_to(ROOT)}: delimitadores não fechados: {''.join(stack)}")

    # Verificar equilíbrio básico de blocos (function/if/for/while/repeat vs end/until)
    tokens = re.findall(r"\b[a-zA-Z_][a-zA-Z0-9_]*\b", cleaned)
    block_depth = 0
    repeat_depth = 0
    for tok in tokens:
        if tok in ("function", "if", "for", "while"):
            block_depth += 1
        elif tok == "repeat":
            repeat_depth += 1
        elif tok == "end":
            block_depth -= 1
            if block_depth < 0:
                errors.append(f"{path.relative_to(ROOT)}: 'end' excedente")
                break
        elif tok == "until":
            repeat_depth -= 1
            if repeat_depth < 0:
                errors.append(f"{path.relative_to(ROOT)}: 'until' sem 'repeat'")
                break
    if block_depth != 0:
        errors.append(f"{path.relative_to(ROOT)}: desbalanceamento de blocos (saldo={block_depth})")
    if repeat_depth != 0:
        errors.append(f"{path.relative_to(ROOT)}: desbalanceamento de repeat/until (saldo={repeat_depth})")

    return errors


def check_external_lua_tools(lua_files: list[Path]) -> tuple[list[str], list[str]]:
    errors = []
    notes = []
    luac = shutil.which("luac")
    luacheck = shutil.which("luacheck")

    if luac:
        for f in lua_files:
            res = subprocess.run([luac, "-p", str(f)], capture_output=True, text=True)
            if res.returncode != 0:
                errors.append(f"luac -p falhou em {f.relative_to(ROOT)}: {res.stderr.strip()}")
        notes.append(f"luac -p: OK ({len(lua_files)} arquivos)")
    else:
        notes.append("luac não encontrado no PATH (usada checagem léxica/estrutural interna)")

    if luacheck:
        res = subprocess.run([luacheck, str(LUA_DIR)], capture_output=True, text=True)
        if res.returncode != 0:
            errors.append(f"luacheck reportou problemas:\n{res.stdout.strip()}")
        else:
            notes.append("luacheck: OK")
    else:
        notes.append("luacheck não encontrado no PATH")

    return errors, notes


def check_duplicates_in_constants() -> list[str]:
    errors = []
    constants_path = LUA_DIR / "lib" / "lumusot_constants.lua"
    text = constants_path.read_text(encoding="utf-8")

    # Storages (faixa 60000–69999)
    storage_matches = re.findall(r"([A-Z0-9_]+)\s*=\s*(6\d{4})\b", text)
    seen_storages: dict[str, str] = {}
    for name, val in storage_matches:
        if val in seen_storages:
            errors.append(f"Storage duplicado {val}: {seen_storages[val]} e {name}")
        seen_storages[val] = name

    # Item IDs (verifica duplicidade separadamente em NATIVE_ITEMS e CUSTOM_ITEMS)
    for table_name in ("NATIVE_ITEMS", "CUSTOM_ITEMS"):
        block = re.search(rf"local\s+{table_name}\s*=\s*\{{(.*?)\n\}}", text, re.S)
        if block:
            item_matches = re.findall(r"([A-Z0-9_]+)\s*=\s*(\d+)\b", block.group(1))
            seen_items: dict[str, str] = {}
            for name, val in item_matches:
                if val in seen_items:
                    errors.append(f"Item ID duplicado em {table_name} ({val}): {seen_items[val]} e {name}")
                seen_items[val] = name

    return errors


def check_duplicate_spells() -> list[str]:
    errors = []
    seen_ids: dict[str, str] = {}
    seen_words: dict[str, str] = {}
    for spell_file in sorted((LUA_DIR / "spells").glob("*.lua")):
        text = spell_file.read_text(encoding="utf-8")
        m_id = re.search(r"spell:id\((\d+)\)", text)
        m_words = re.search(r'spell:words\("([^"]+)"\)', text)
        if not m_id:
            errors.append(f"{spell_file.name}: spell:id() ausente")
        else:
            sid = m_id.group(1)
            if sid in seen_ids:
                errors.append(f"Spell ID duplicado {sid}: {seen_ids[sid]} e {spell_file.name}")
            seen_ids[sid] = spell_file.name
        if not m_words:
            errors.append(f"{spell_file.name}: spell:words() ausente")
        else:
            w = m_words.group(1).lower()
            if w in seen_words:
                errors.append(f"Spell words duplicado '{w}': {seen_words[w]} e {spell_file.name}")
            seen_words[w] = spell_file.name
    return errors


def check_xml_files() -> list[str]:
    errors = []
    if not XML_DIR.exists():
        return errors

    defined_custom_items = set()
    for xml_file in sorted(XML_DIR.glob("*.xml")):
        try:
            tree = ET.parse(xml_file)
            root = tree.getroot()
            if root.tag == "vocations":
                seen = set()
                for voc in root.findall("vocation"):
                    vid = voc.attrib.get("id")
                    if vid in seen:
                        errors.append(f"{xml_file.name}: vocation id duplicado '{vid}'")
                    seen.add(vid)
            elif root.tag == "items":
                seen = set()
                for it in root.findall("item"):
                    iid = it.attrib.get("id")
                    if iid in seen:
                        errors.append(f"{xml_file.name}: item id duplicado '{iid}'")
                    seen.add(iid)
                    defined_custom_items.add(iid)
        except ET.ParseError as exc:
            errors.append(f"{xml_file.relative_to(ROOT)}: XML inválido ({exc})")

    # Cross-check: todo item 500xx em CUSTOM_ITEMS precisa existir em items_lumusot.xml
    constants_text = (LUA_DIR / "lib" / "lumusot_constants.lua").read_text(encoding="utf-8")
    items_block = re.search(r"local\s+CUSTOM_ITEMS\s*=\s*\{(.*?)\n\}", constants_text, re.S)
    if items_block and defined_custom_items:
        for name, val in re.findall(r"([A-Z0-9_]+)\s*=\s*(50\d{3})\b", items_block.group(1)):
            if val not in defined_custom_items:
                errors.append(f"Item {name} ({val}) em CUSTOM_ITEMS não encontrado em items_lumusot.xml")

    return errors


def check_dmca_terms() -> list[str]:
    errors = []
    scan_dirs = [SERVER_DIR]
    if CLIENT_MODS_DIR.exists():
        scan_dirs.append(CLIENT_MODS_DIR)
    for base in scan_dirs:
        for path in sorted(base.rglob("*")):
            if not path.is_file():
                continue
            content = path.read_text(encoding="utf-8", errors="ignore").lower()
            for term in FORBIDDEN_TERMS:
                if term in content:
                    errors.append(f"Termo proibido (Spec 009) '{term}' encontrado em {path.relative_to(ROOT)}")
    return errors


def main() -> int:
    lua_files = sorted(LUA_DIR.rglob("*.lua"))
    if CLIENT_MODS_DIR.exists():
        lua_files.extend(sorted(CLIENT_MODS_DIR.rglob("*.lua")))
    all_errors: list[str] = []

    for f in lua_files:
        all_errors.extend(check_lua_balance(f))

    ext_errors, notes = check_external_lua_tools(lua_files)
    all_errors.extend(ext_errors)
    all_errors.extend(check_duplicates_in_constants())
    all_errors.extend(check_duplicate_spells())
    all_errors.extend(check_xml_files())
    all_errors.extend(check_dmca_terms())

    print(f"Arquivos Lua verificados: {len(lua_files)}")
    for n in notes:
        print(f"- {n}")

    if all_errors:
        print("\nERROS ENCONTRADOS:")
        for err in all_errors:
            print(f"- {err}")
        return 1

    print("\nVALIDAÇÃO AI-DLC CONCLUÍDA: 0 erros, 0 duplicidades, 0 termos de terceiros (Spec 009 OK).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
