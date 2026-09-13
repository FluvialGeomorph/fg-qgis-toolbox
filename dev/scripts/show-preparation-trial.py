"""QGIS --code entry: show the prepared form; never run the analyst's algorithm."""
import json
import os
from pathlib import Path
from qgis.core import QgsApplication
from qgis.PyQt.QtCore import QTimer
from qgis.utils import iface

_fg_trial_root = Path(os.environ["FGQGIS_PREPARATION_TRIAL"])
_fg_trial_attempts = 0
def _fg_show_trial():
    global _fg_trial_attempts, _fg_trial_dialog
    _fg_trial_attempts += 1
    if not QgsApplication.processingRegistry().algorithmById("r:fgrecordterrainprocessing"):
        if _fg_trial_attempts < 20:
            QTimer.singleShot(1000, _fg_show_trial)
        else:
            (_fg_trial_root / "window-status.json").write_text(json.dumps({"form_ready":False,"reason":"Algorithm not registered"}))
        return
    try:
        from processing import createAlgorithmDialog
        parameters = json.loads((_fg_trial_root / "parameters.json").read_text())
        _fg_trial_dialog = createAlgorithmDialog("r:fgrecordterrainprocessing",parameters)
        _fg_trial_dialog.setWindowTitle("Analyst trial - Record Terrain Preparation")
        _fg_trial_dialog.resize(1100,900)
        iface.mainWindow().showNormal()
        _fg_trial_dialog.show(); _fg_trial_dialog.raise_()
        (_fg_trial_root / "window-status.json").write_text(json.dumps({"form_ready":True,"algorithm_run":False}))
    except Exception as error:
        (_fg_trial_root / "window-status.json").write_text(json.dumps({"form_ready":False,"reason":str(error)}))
QTimer.singleShot(1500, _fg_show_trial)
