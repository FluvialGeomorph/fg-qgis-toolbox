"""Stage a hash-pinned, development-only copy of the text/cancellation provider.

Arguments: source plugin-parent, NEW destination plugin-parent within check-output.
No installed profile or source plugin is modified.
"""
import hashlib
import json
from pathlib import Path
import shutil
import sys

source = Path(sys.argv[1]).resolve() / "processing_r"
parent = Path(sys.argv[2]).resolve()
dev = Path(__file__).resolve().parents[1]
assert parent.is_relative_to((dev / "check-output").resolve())
assert not parent.is_relative_to(source)
path = source / "processing/algorithm.py"
assert hashlib.sha256(path.read_bytes()).hexdigest() == "8c3df3ab4de6ed28d69a100dc73c6ce3a0a29b91d66ffa0af2c3f6bffa5e89ee"
metadata = (source / "metadata.txt").read_text(encoding="utf-8")
assert "version=4.1.0-fg-text1\n" in metadata
parent.mkdir(parents=True, exist_ok=False)
target = parent / "processing_r"
shutil.copytree(source,target,ignore=shutil.ignore_patterns("__pycache__","*.pyc"))
code = path.read_text(encoding="utf-8")
anchor = "from processing_r.processing.fg_cancel import ensure_not_canceled\n"
assert code.count(anchor) == 1
code = code.replace(anchor,anchor + "from processing_r.processing.fg_parameter_types import native_parameter_view\n")
start = code.index("    def build_import_commands(")
end = code.index("    def expression_as_r_command(",start)
body = code[start:end]
anchor = "        for param in self.parameterDefinitions():\n"
assert body.count(anchor) == 1
body = body.replace(anchor,anchor + "            param = native_parameter_view(param)\n")
code = code[:start] + body + code[end:]
# Enum option lookup must use the restored view too, not retrieve the bad view again.
start = code.index("    def process_enum(")
body = code[start:]
assert body.count("self.parameterDefinition(param.name()).options()") == 2
body = body.replace("self.parameterDefinition(param.name()).options()", "param.options()")
code = code[:start] + body
(target / "processing/algorithm.py").write_text(code,encoding="utf-8")
shutil.copyfile(dev / "patches/r-provider-parameter-types/fg_parameter_types.py",
                target / "processing/fg_parameter_types.py")
(target / "metadata.txt").write_text(metadata.replace("version=4.1.0-fg-text1\n",
    "version=4.1.0-fg-types1\n",1),encoding="utf-8")
def files(folder):
    return {f.relative_to(folder).as_posix():hashlib.sha256(f.read_bytes()).hexdigest()
            for f in sorted(folder.rglob("*")) if f.is_file() and "__pycache__" not in f.parts and f.suffix != ".pyc"}
before, after = files(source), files(target)
changed = [k for k in before if before[k] != after[k]]
assert set(changed) == {"metadata.txt","processing/algorithm.py"}
assert set(after)-set(before) == {"processing/fg_parameter_types.py"}
(parent / "candidate.json").write_text(json.dumps(dict(status="development-only-not-deployed",
    base="4.1.0-fg-text1",candidate="4.1.0-fg-types1",changed_files=changed,
    added_files=["processing/fg_parameter_types.py"],source_hashes=before,candidate_hashes=after),indent=2),encoding="utf-8")
print("Staged parameter-view candidate at " + str(parent))
