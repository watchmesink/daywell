#!/usr/bin/env python3
"""Check the current US listing, on-device names and both iPhone screenshot sets."""
from pathlib import Path
import plistlib
import re
import struct
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
KIT = ROOT / "publishing"
LIMITS = {"Name": 30, "Subtitle": 30, "Promotional text": 170, "Keywords": 100,
          "Description": 4000, "What’s New": 4000, "Review notes": 4000}


def check(condition, message):
    if not condition:
        raise SystemExit(message)


def store_fields():
    listing = (KIT / "app-store-listing.md").read_text(encoding="utf-8")
    fields = {}
    for section in listing.split("\n## ")[1:]:
        key, _, content = section.partition("\n")
        if key in LIMITS:
            check(key not in fields, f"Repeated field: {key}")
            fields[key] = content.strip()
    notes = (KIT / "app-review-notes.md").read_text(encoding="utf-8")
    fields["Review notes"] = notes.partition("\n")[2].strip()
    return fields


def check_fields(fields):
    for key, limit in LIMITS.items():
        value = fields.get(key, "")
        size = len(value.encode("utf-8")) if key == "Keywords" else len(value)
        check(0 < size <= limit, f"Missing or overlong {key}: {size}/{limit}")
        check("daywell" not in value.casefold(), f"Old name in {key}")
        print(f"{key}: {size}/{limit}" + (" bytes" if key == "Keywords" else ""))

    keywords = fields["Keywords"].casefold().split(",")
    check(all(len(term) > 2 and term == term.strip() for term in keywords), "Invalid keyword separator or length")
    used = set(re.findall(r"\w+", (fields["Name"] + " " + fields["Subtitle"]).casefold()))
    used.add("productivity")
    for term in keywords:
        for word in term.split():
            check(word not in used, f"Repeated keyword: {word}")
            used.add(word)


def check_names(title):
    plists = {path.name: plistlib.loads(path.read_bytes())
              for path in (ROOT / "Config").glob("*-Info.plist")}
    check(len(plists) == 5, "Expected the app and four extensions")
    app = plists["App-Info.plist"]
    short_name = app["CFBundleDisplayName"]
    check(short_name and short_name in title, "Home Screen label is missing from the store title")
    check(app["CFBundleName"] == short_name, "Bundle name does not match the Home Screen label")
    for path, plist in plists.items():
        name = plist["CFBundleDisplayName"]
        check(name == short_name or name.startswith(short_name + " "), f"Unexpected name in {path}")
        check("daywell" not in name.casefold(), f"Old name in {path}")
    launch = ET.parse(ROOT / "App/LaunchScreen.storyboard").find(".//label[@id='launch-title']")
    check(launch is not None and launch.get("text") == short_name, "Launch screen label mismatch")
    for file in ("index.html", "privacy.html", "support.html"):
        html = (ROOT / "docs" / file).read_text(encoding="utf-8")
        check(short_name in html and "daywell" not in html.casefold(), f"Check public name in {file}")
    print(f"Home Screen and launch screen: {short_name}")


def check_images():
    sizes = {"6.3-inch": (1206, 2622), "6.9-inch": (1320, 2868)}
    reference = None
    for folder, dimensions in sizes.items():
        images = sorted((KIT / "screenshots" / folder).glob("*.png"))
        check(len(images) == 5, f"Expected five images in {folder}")
        names = [image.name for image in images]
        check(reference is None or names == reference, "Screenshot sets differ")
        reference = names
        for position, path in enumerate(images, 1):
            check(path.name.startswith(f"{position:02d}-"), f"Unexpected screenshot order: {path}")
            with path.open("rb") as stream:
                header = stream.read(26)
            check(header[:8] == b"\x89PNG\r\n\x1a\n" and header[12:16] == b"IHDR", f"Not PNG: {path}")
            width, height, depth, color = struct.unpack(">IIBB", header[16:26])
            check((width, height) == dimensions and (depth, color) == (8, 2), f"Check RGB format and dimensions: {path}")
        print(f"{folder}: five RGB screenshots")


if __name__ == "__main__":
    fields = store_fields()
    check_fields(fields)
    check_names(fields["Name"])
    check_images()
