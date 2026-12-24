STRINGS.CHARACTERS.SARKAZDANCER = require "speech_waxwell"

-- 必须先初始化 speech_waxwell，再加载 PO，避免覆盖舞者专属台词与检视语。
RegisterPOFile(GetModConfigData("language") or "auto", {
    zh = "languages/sarkazdancer_chinese_s.po",
    en = "languages/sarkazdancer_english.po",
})
