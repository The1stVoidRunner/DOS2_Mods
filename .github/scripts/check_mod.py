"""Checks a mod before it's uploaded to Nexus. Doesn't change anything."""

import glob
import json
import os
import re
import sys
import urllib.error
import urllib.request

API = os.environ.get("NEXUS_API", "https://api.nexusmods.com/v3")


def fail(message):
    print(f"::error::{message}")
    sys.exit(1)


def find_one(pattern):
    files = glob.glob(pattern)
    if len(files) != 1:
        fail(f"Expected one file for {pattern}, found {len(files)}")
    return files[0]


def read_version(meta_file):
    """The game stores the version as one number, 335544320 is 1.4.0.0"""
    with open(meta_file, encoding="utf-8-sig") as file:
        meta = file.read()

    # The first Version in ModuleInfo belongs to this mod, the others are dependencies
    module_info = meta[meta.index('id="ModuleInfo"'):]
    number = int(re.search(r'id="Version" value="(\d+)"', module_info).group(1))

    parts = [number >> 28, (number >> 24) & 15, (number >> 16) & 255, number & 65535]
    while len(parts) > 2 and parts[-1] == 0:
        parts.pop()
    return ".".join(str(part) for part in parts)


def get_nexus_files(mod_id, key):
    request = urllib.request.Request(
        f"{API}/mods/{mod_id}/files",
        headers={"apikey": key, "User-Agent": "DOS2_Mods-check"},
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            data = json.load(response)["data"]
    except urllib.error.HTTPError as error:
        if error.code in (401, 403):
            fail(f"Nexus refused the API key ({error.code})")
        fail(f"Nexus returned an error for mod {mod_id} ({error.code})")

    if isinstance(data, dict):
        data = next(value for value in data.values() if isinstance(value, list))
    return {str(file["id"]): file["name"] for file in data}


folder = os.environ["MOD_FOLDER"]
key = os.environ.get("NEXUS_KEY", "")
file_id = os.environ["FILE_ID"]

pak = find_one(f"{folder}/download/*.pak")
version = read_version(find_one(f"{folder}/source/Mods/*/meta.lsx"))

with open(f"{folder}/README.md", encoding="utf-8") as readme:
    if f"Version {version}\n" not in readme.read():
        fail(f"The mod is version {version}, but the Readme says something else")

if not key:
    fail("The NEXUSMODS_API_KEY secret is missing")

files = get_nexus_files(os.environ["MOD_ID"], key)
if file_id not in files:
    known = ", ".join(f"{id} ({name})" for id, name in files.items())
    fail(f"File {file_id} isn't on this mod page. Files there: {known}")

print(f"Mod:     {os.path.basename(pak)}")
print(f"Version: {version}")
print(f"Nexus:   {files[file_id]} (file {file_id})")

with open(os.environ["GITHUB_OUTPUT"], "a") as output:
    output.write(f"version={version}\n")
