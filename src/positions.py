"""Reference and additional position groups from the FIFA position list."""
from dataclasses import dataclass

CLASSES = ("Hậu vệ", "Tiền vệ", "Tiền đạo")
_GROUP_CODES = (
    "CB LCB RCB LB RB LWB RWB",
    "CDM LDM RDM CM LCM RCM CAM LAM RAM LM RM",
    "ST LS RS CF LF RF LW RW",
)
POSITION_GROUP = {
    position: group
    for group, codes in zip(CLASSES, _GROUP_CODES, strict=True)
    for position in codes.split()
}


@dataclass(frozen=True)
class PositionLabel:
    status: str
    primary: str | None = None
    groups: tuple[str, ...] = ()
    unknown: tuple[str, ...] = ()


def label_positions(raw):
    if not isinstance(raw, str):
        return PositionLabel("missing")
    codes = tuple(code.strip().upper() for code in raw.split(",") if code.strip())
    if not codes:
        return PositionLabel("missing")
    unknown = tuple(sorted(set(codes) - POSITION_GROUP.keys() - {"GK"}))
    if unknown:
        return PositionLabel("unknown", unknown=unknown)
    if codes[0] == "GK":
        return PositionLabel("goalkeeper")
    primary = POSITION_GROUP[codes[0]]
    groups = tuple(dict.fromkeys(POSITION_GROUP[code] for code in codes if code != "GK"))
    return PositionLabel("valid", primary=primary, groups=groups)
