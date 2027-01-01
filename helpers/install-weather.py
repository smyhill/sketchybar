#!/usr/bin/python3
"""Create and sign a local Apple Weather shortcut, then open its import sheet."""
import pathlib
import plistlib
import subprocess
import tempfile
import uuid


def action(name, **parameters):
    return {"WFWorkflowActionIdentifier": "is.workflow.actions." + name,
            "WFWorkflowActionParameters": parameters}


def property_token(source, name):
    return {"Type": "ActionOutput", "OutputUUID": source,
            "OutputName": "Weather Conditions",
            "Aggrandizements": [{"Type": "WFPropertyVariableAggrandizement",
                                 "PropertyName": name}]}


def workflow():
    source = str(uuid.uuid4()).upper()
    template = {"WFSerializationType": "WFTextTokenString",
                "Value": {"string": "\ufffc\n\ufffc",
                          "attachmentsByRange": {
                              "{0, 1}": property_token(source, "Temperature"),
                              "{2, 1}": property_token(source, "Condition")}}}
    return {
        "WFWorkflowIcon": {"WFWorkflowIconStartColor": 4282601983,
                           "WFWorkflowIconGlyphNumber": 59511},
        "WFWorkflowClientVersion": "2605",
        "WFWorkflowMinimumClientVersion": 900,
        "WFWorkflowMinimumClientVersionString": "900",
        "WFWorkflowInputContentItemClasses": [],
        "WFWorkflowOutputContentItemClasses": [],
        "WFWorkflowImportQuestions": [],
        "WFWorkflowTypes": [],
        "WFWorkflowActions": [
            action("weather.currentconditions", UUID=source,
                   WFWeatherLocation="Current Location"),
            action("gettext", WFTextActionText=template)
        ]
    }


if __name__ == "__main__":
    name = "SketchyBar Weather"
    installed = subprocess.check_output(["/usr/bin/shortcuts", "list"], text=True)
    if name in installed.splitlines():
        print(f"{name} is already installed. Run it once to check location access.")
    else:
        folder = pathlib.Path.home() / "Library/Caches/sketchybar/weather-setup"
        folder.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=folder) as tmp:
            raw = pathlib.Path(tmp) / "weather.shortcut"
            signed = pathlib.Path(tmp) / (name + ".shortcut")
            raw.write_bytes(plistlib.dumps(workflow(), fmt=plistlib.FMT_BINARY))
            subprocess.run(["/usr/bin/shortcuts", "sign", "--mode", "anyone",
                            "-i", raw, "-o", signed], check=True)
            target = folder / signed.name
            signed.replace(target)
        subprocess.run(["/usr/bin/open", target], check=True)
