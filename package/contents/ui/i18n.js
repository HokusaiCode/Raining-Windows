.pragma library

// Every text on the settings page. The names of the windows are in windows.js.
// To add a language: a line in "languages", a flag, a block in "texts", and a name for
// each window under the same code.
const languages = [
    { code: "en", name: "English" },
    { code: "ja", name: "日本語" },
    { code: "fr", name: "Français" },
    { code: "de", name: "Deutsch" },
    { code: "zh", name: "繁體中文" }
]

// Drawn here rather than as emoji, which need a font that not everybody has.
const flags = {
    en: `<rect width="60" height="40" fill="#fff"/>
        <path d="M0 1.54H60M0 7.69H60M0 13.85H60M0 20.00H60M0 26.15H60M0 32.31H60M0 38.46H60" stroke="#b22234" stroke-width="3.08"/>
        <rect width="24" height="21.54" fill="#3c3b6e"/>
        <path d="M2.00 1.20L2.21 1.86L2.90 1.86L2.35 2.27L2.56 2.92L2.00 2.52L1.44 2.92L1.65 2.27L1.10 1.86L1.79 1.86zM6.00 1.20L6.21 1.86L6.90 1.86L6.35 2.27L6.56 2.92L6.00 2.52L5.44 2.92L5.65 2.27L5.10 1.86L5.79 1.86zM10.00 1.20L10.21 1.86L10.90 1.86L10.35 2.27L10.56 2.92L10.00 2.52L9.44 2.92L9.65 2.27L9.10 1.86L9.79 1.86zM14.00 1.20L14.21 1.86L14.90 1.86L14.35 2.27L14.56 2.92L14.00 2.52L13.44 2.92L13.65 2.27L13.10 1.86L13.79 1.86zM18.00 1.20L18.21 1.86L18.90 1.86L18.35 2.27L18.56 2.92L18.00 2.52L17.44 2.92L17.65 2.27L17.10 1.86L17.79 1.86zM22.00 1.20L22.21 1.86L22.90 1.86L22.35 2.27L22.56 2.92L22.00 2.52L21.44 2.92L21.65 2.27L21.10 1.86L21.79 1.86zM4.00 3.36L4.21 4.01L4.90 4.01L4.35 4.42L4.56 5.08L4.00 4.67L3.44 5.08L3.65 4.42L3.10 4.01L3.79 4.01zM8.00 3.36L8.21 4.01L8.90 4.01L8.35 4.42L8.56 5.08L8.00 4.67L7.44 5.08L7.65 4.42L7.10 4.01L7.79 4.01zM12.00 3.36L12.21 4.01L12.90 4.01L12.35 4.42L12.56 5.08L12.00 4.67L11.44 5.08L11.65 4.42L11.10 4.01L11.79 4.01zM16.00 3.36L16.21 4.01L16.90 4.01L16.35 4.42L16.56 5.08L16.00 4.67L15.44 5.08L15.65 4.42L15.10 4.01L15.79 4.01zM20.00 3.36L20.21 4.01L20.90 4.01L20.35 4.42L20.56 5.08L20.00 4.67L19.44 5.08L19.65 4.42L19.10 4.01L19.79 4.01zM2.00 5.51L2.21 6.17L2.90 6.17L2.35 6.57L2.56 7.23L2.00 6.82L1.44 7.23L1.65 6.57L1.10 6.17L1.79 6.17zM6.00 5.51L6.21 6.17L6.90 6.17L6.35 6.57L6.56 7.23L6.00 6.82L5.44 7.23L5.65 6.57L5.10 6.17L5.79 6.17zM10.00 5.51L10.21 6.17L10.90 6.17L10.35 6.57L10.56 7.23L10.00 6.82L9.44 7.23L9.65 6.57L9.10 6.17L9.79 6.17zM14.00 5.51L14.21 6.17L14.90 6.17L14.35 6.57L14.56 7.23L14.00 6.82L13.44 7.23L13.65 6.57L13.10 6.17L13.79 6.17zM18.00 5.51L18.21 6.17L18.90 6.17L18.35 6.57L18.56 7.23L18.00 6.82L17.44 7.23L17.65 6.57L17.10 6.17L17.79 6.17zM22.00 5.51L22.21 6.17L22.90 6.17L22.35 6.57L22.56 7.23L22.00 6.82L21.44 7.23L21.65 6.57L21.10 6.17L21.79 6.17zM4.00 7.67L4.21 8.32L4.90 8.32L4.35 8.73L4.56 9.38L4.00 8.98L3.44 9.38L3.65 8.73L3.10 8.32L3.79 8.32zM8.00 7.67L8.21 8.32L8.90 8.32L8.35 8.73L8.56 9.38L8.00 8.98L7.44 9.38L7.65 8.73L7.10 8.32L7.79 8.32zM12.00 7.67L12.21 8.32L12.90 8.32L12.35 8.73L12.56 9.38L12.00 8.98L11.44 9.38L11.65 8.73L11.10 8.32L11.79 8.32zM16.00 7.67L16.21 8.32L16.90 8.32L16.35 8.73L16.56 9.38L16.00 8.98L15.44 9.38L15.65 8.73L15.10 8.32L15.79 8.32zM20.00 7.67L20.21 8.32L20.90 8.32L20.35 8.73L20.56 9.38L20.00 8.98L19.44 9.38L19.65 8.73L19.10 8.32L19.79 8.32zM2.00 9.82L2.21 10.48L2.90 10.48L2.35 10.88L2.56 11.54L2.00 11.13L1.44 11.54L1.65 10.88L1.10 10.48L1.79 10.48zM6.00 9.82L6.21 10.48L6.90 10.48L6.35 10.88L6.56 11.54L6.00 11.13L5.44 11.54L5.65 10.88L5.10 10.48L5.79 10.48zM10.00 9.82L10.21 10.48L10.90 10.48L10.35 10.88L10.56 11.54L10.00 11.13L9.44 11.54L9.65 10.88L9.10 10.48L9.79 10.48zM14.00 9.82L14.21 10.48L14.90 10.48L14.35 10.88L14.56 11.54L14.00 11.13L13.44 11.54L13.65 10.88L13.10 10.48L13.79 10.48zM18.00 9.82L18.21 10.48L18.90 10.48L18.35 10.88L18.56 11.54L18.00 11.13L17.44 11.54L17.65 10.88L17.10 10.48L17.79 10.48zM22.00 9.82L22.21 10.48L22.90 10.48L22.35 10.88L22.56 11.54L22.00 11.13L21.44 11.54L21.65 10.88L21.10 10.48L21.79 10.48zM4.00 11.97L4.21 12.63L4.90 12.63L4.35 13.04L4.56 13.69L4.00 13.29L3.44 13.69L3.65 13.04L3.10 12.63L3.79 12.63zM8.00 11.97L8.21 12.63L8.90 12.63L8.35 13.04L8.56 13.69L8.00 13.29L7.44 13.69L7.65 13.04L7.10 12.63L7.79 12.63zM12.00 11.97L12.21 12.63L12.90 12.63L12.35 13.04L12.56 13.69L12.00 13.29L11.44 13.69L11.65 13.04L11.10 12.63L11.79 12.63zM16.00 11.97L16.21 12.63L16.90 12.63L16.35 13.04L16.56 13.69L16.00 13.29L15.44 13.69L15.65 13.04L15.10 12.63L15.79 12.63zM20.00 11.97L20.21 12.63L20.90 12.63L20.35 13.04L20.56 13.69L20.00 13.29L19.44 13.69L19.65 13.04L19.10 12.63L19.79 12.63zM2.00 14.13L2.21 14.78L2.90 14.78L2.35 15.19L2.56 15.85L2.00 15.44L1.44 15.85L1.65 15.19L1.10 14.78L1.79 14.78zM6.00 14.13L6.21 14.78L6.90 14.78L6.35 15.19L6.56 15.85L6.00 15.44L5.44 15.85L5.65 15.19L5.10 14.78L5.79 14.78zM10.00 14.13L10.21 14.78L10.90 14.78L10.35 15.19L10.56 15.85L10.00 15.44L9.44 15.85L9.65 15.19L9.10 14.78L9.79 14.78zM14.00 14.13L14.21 14.78L14.90 14.78L14.35 15.19L14.56 15.85L14.00 15.44L13.44 15.85L13.65 15.19L13.10 14.78L13.79 14.78zM18.00 14.13L18.21 14.78L18.90 14.78L18.35 15.19L18.56 15.85L18.00 15.44L17.44 15.85L17.65 15.19L17.10 14.78L17.79 14.78zM22.00 14.13L22.21 14.78L22.90 14.78L22.35 15.19L22.56 15.85L22.00 15.44L21.44 15.85L21.65 15.19L21.10 14.78L21.79 14.78zM4.00 16.28L4.21 16.94L4.90 16.94L4.35 17.34L4.56 18.00L4.00 17.59L3.44 18.00L3.65 17.34L3.10 16.94L3.79 16.94zM8.00 16.28L8.21 16.94L8.90 16.94L8.35 17.34L8.56 18.00L8.00 17.59L7.44 18.00L7.65 17.34L7.10 16.94L7.79 16.94zM12.00 16.28L12.21 16.94L12.90 16.94L12.35 17.34L12.56 18.00L12.00 17.59L11.44 18.00L11.65 17.34L11.10 16.94L11.79 16.94zM16.00 16.28L16.21 16.94L16.90 16.94L16.35 17.34L16.56 18.00L16.00 17.59L15.44 18.00L15.65 17.34L15.10 16.94L15.79 16.94zM20.00 16.28L20.21 16.94L20.90 16.94L20.35 17.34L20.56 18.00L20.00 17.59L19.44 18.00L19.65 17.34L19.10 16.94L19.79 16.94zM2.00 18.43L2.21 19.09L2.90 19.09L2.35 19.50L2.56 20.15L2.00 19.75L1.44 20.15L1.65 19.50L1.10 19.09L1.79 19.09zM6.00 18.43L6.21 19.09L6.90 19.09L6.35 19.50L6.56 20.15L6.00 19.75L5.44 20.15L5.65 19.50L5.10 19.09L5.79 19.09zM10.00 18.43L10.21 19.09L10.90 19.09L10.35 19.50L10.56 20.15L10.00 19.75L9.44 20.15L9.65 19.50L9.10 19.09L9.79 19.09zM14.00 18.43L14.21 19.09L14.90 19.09L14.35 19.50L14.56 20.15L14.00 19.75L13.44 20.15L13.65 19.50L13.10 19.09L13.79 19.09zM18.00 18.43L18.21 19.09L18.90 19.09L18.35 19.50L18.56 20.15L18.00 19.75L17.44 20.15L17.65 19.50L17.10 19.09L17.79 19.09zM22.00 18.43L22.21 19.09L22.90 19.09L22.35 19.50L22.56 20.15L22.00 19.75L21.44 20.15L21.65 19.50L21.10 19.09L21.79 19.09z" fill="#fff"/>`,
    ja: `<rect width="60" height="40" fill="#fff"/>
        <circle cx="30" cy="20" r="12" fill="#bc002d"/>`,
    fr: `<rect width="60" height="40" fill="#fff"/>
        <rect width="20" height="40" fill="#0055a4"/>
        <rect x="40" width="20" height="40" fill="#ef4135"/>`,
    de: `<rect width="60" height="40" fill="#000"/>
        <rect y="13.33" width="60" height="13.34" fill="#d00"/>
        <rect y="26.67" width="60" height="13.33" fill="#fc0"/>`,
    zh: `<rect width="60" height="40" fill="#fe0000"/>
        <rect width="30" height="20" fill="#000095"/>
        <polygon points="15.00,2.50 16.00,6.25 18.75,3.50 17.74,7.26 21.50,6.25 18.75,9.00 22.50,10.00 18.75,11.00 21.50,13.75 17.74,12.74 18.75,16.50 16.00,13.75 15.00,17.50 14.00,13.75 11.25,16.50 12.26,12.74 8.50,13.75 11.25,11.00 7.50,10.00 11.25,9.00 8.50,6.25 12.26,7.26 11.25,3.50 14.00,6.25" fill="#fff"/>
        <circle cx="15" cy="10" r="4.25" fill="#000095"/>
        <circle cx="15" cy="10" r="3.75" fill="#fff"/>`
}

function flag(code) {
    const open = '<svg xmlns="http://www.w3.org/2000/svg" width="60" height="40" viewBox="0 0 60 40">'
    return flags[code] ? "data:image/svg+xml;utf8," + encodeURIComponent(open + flags[code] + "</svg>") : ""
}

// The chosen language, or else that of the system, or else English.
function resolve(chosen, system) {
    const known = code => languages.some(l => l.code === code)
    const own = system.slice(0, 2)
    return known(chosen) ? chosen : known(own) ? own : "en"
}

const texts = {
    en: {
        automatic: "Automatic",
        preview: "Preview",
        mode: "Mode:",
        framed: "Built-in window",
        fullscreen: "Full screen",
        fullscreenHint: "The desktop is the window: it rains on the desktop you have",
        window: "Window:",
        scenery: "View outside:",
        background: "Background:",
        choose: "Choose…",
        effects: "Effects",
        frost: "Frosted glass",
        mist: "Mist",
        dropAmount: "Number of drops",
        clustering: "Drop spread",
        dropSize: "Drop size",
        rainAmount: "Running drops",
        flowSpeed: "Running speed",
        streaks: "Rain outside",
        wind: "Wind",
        tone: "Tone",
        restore: "Restore defaults",
        pictures: "Pictures",
        editorTitle: "Replace the view outside",
        pickHint: "Choose a picture on the right, then confirm.",
        nodesHint: "Pull the nodes to the window. Double-click a side to add one, right-click to remove one.",
        chooseFolder: "Choose folder…",
        noPictures: "No pictures in this folder",
        confirm: "Confirm",
        nodesBack: "Nodes back to the glass",
        original: "Back to the original view",
        cancel: "Cancel",
        replace: "Replace"
    },
    ja: {
        automatic: "自動",
        preview: "プレビュー",
        mode: "モード：",
        framed: "内蔵の窓",
        fullscreen: "全画面",
        fullscreenHint: "デスクトップがそのまま窓になり、今お使いの画面に雨が降ります",
        window: "窓の種類：",
        scenery: "窓の外の景色：",
        background: "背景画像：",
        choose: "画像を選ぶ…",
        effects: "効果の調整",
        frost: "すりガラス",
        mist: "もや",
        dropAmount: "水滴の量",
        clustering: "水滴の密集度",
        dropSize: "水滴の大きさ",
        rainAmount: "雨の強さ",
        flowSpeed: "流れる速さ",
        streaks: "窓の外の雨",
        wind: "風向き",
        tone: "色合い",
        restore: "初期設定に戻す",
        pictures: "画像",
        editorTitle: "窓の外の景色を替える",
        pickHint: "右側で画像を選び、「決定」を押してください。",
        nodesHint: "点を動かして窓に合わせます。辺をダブルクリックで点を追加、点を右クリックで削除。",
        chooseFolder: "フォルダーを選ぶ…",
        noPictures: "このフォルダーに画像はありません",
        confirm: "決定",
        nodesBack: "点をガラスの縁に戻す",
        original: "元の景色に戻す",
        cancel: "キャンセル",
        replace: "置き換える"
    },
    fr: {
        automatic: "Automatique",
        preview: "Aperçu",
        mode: "Mode :",
        framed: "Fenêtre intégrée",
        fullscreen: "Plein écran",
        fullscreenHint: "Le bureau devient la fenêtre : il pleut sur votre bureau actuel",
        window: "Fenêtre :",
        scenery: "Vue extérieure :",
        background: "Image de fond :",
        choose: "Choisir une image…",
        effects: "Effets",
        frost: "Verre dépoli",
        mist: "Brume",
        dropAmount: "Nombre de gouttes",
        clustering: "Densité des gouttes",
        dropSize: "Taille des gouttes",
        rainAmount: "Force de la pluie",
        flowSpeed: "Vitesse des gouttes",
        streaks: "Pluie au-dehors",
        wind: "Vent",
        tone: "Teinte",
        restore: "Valeurs par défaut",
        pictures: "Images",
        editorTitle: "Remplacer la vue extérieure",
        pickHint: "Choisissez une image à droite, puis confirmez.",
        nodesHint: "Placez les points sur les bords de la fenêtre. Double-clic sur un côté pour en ajouter un, clic droit pour en supprimer un.",
        chooseFolder: "Choisir un dossier…",
        noPictures: "Aucune image dans ce dossier",
        confirm: "Confirmer",
        nodesBack: "Points au bord de la vitre",
        original: "Revenir à la vue d'origine",
        cancel: "Annuler",
        replace: "Remplacer"
    },
    de: {
        automatic: "Automatisch",
        preview: "Vorschau",
        mode: "Modus:",
        framed: "Eingebautes Fenster",
        fullscreen: "Vollbild",
        fullscreenHint: "Der Desktop wird zum Fenster: Es regnet auf Ihrem jetzigen Desktop",
        window: "Fenster:",
        scenery: "Aussicht:",
        background: "Hintergrundbild:",
        choose: "Bild auswählen…",
        effects: "Effekte",
        frost: "Milchglas",
        mist: "Nebel",
        dropAmount: "Tropfenmenge",
        clustering: "Tropfendichte",
        dropSize: "Tropfengröße",
        rainAmount: "Regenstärke",
        flowSpeed: "Fließtempo",
        streaks: "Regen draußen",
        wind: "Wind",
        tone: "Farbton",
        restore: "Standardwerte",
        pictures: "Bilder",
        editorTitle: "Aussicht ersetzen",
        pickHint: "Wählen Sie rechts ein Bild aus und bestätigen Sie.",
        nodesHint: "Ziehen Sie die Punkte an den Fensterrand. Doppelklick auf eine Seite fügt einen Punkt hinzu, Rechtsklick entfernt ihn.",
        chooseFolder: "Ordner auswählen…",
        noPictures: "Keine Bilder in diesem Ordner",
        confirm: "Bestätigen",
        nodesBack: "Punkte zurück zum Glasrand",
        original: "Ursprüngliche Aussicht",
        cancel: "Abbrechen",
        replace: "Ersetzen"
    },
    zh: {
        automatic: "自動",
        preview: "預覽畫面",
        mode: "雨窗模式：",
        framed: "內建窗戶",
        fullscreen: "全螢幕",
        fullscreenHint: "桌面即窗戶，會以現有桌面執行下雨特效",
        window: "窗戶樣式：",
        scenery: "窗外景色：",
        background: "背景圖片：",
        choose: "選擇圖片…",
        effects: "效果調整",
        frost: "毛玻璃",
        mist: "霧氣",
        dropAmount: "水滴多寡",
        clustering: "水滴密度",
        dropSize: "水滴大小",
        rainAmount: "雨勢",
        flowSpeed: "滑落速度",
        streaks: "窗外雨絲",
        wind: "風向",
        tone: "色調",
        restore: "恢復預設",
        pictures: "圖片",
        editorTitle: "替換窗外景色",
        pickHint: "在右邊選一張圖片，再按「確認」。",
        nodesHint: "拉動節點對齊窗戶；雙擊邊線新增節點，右鍵移除節點。",
        chooseFolder: "選擇資料夾…",
        noPictures: "這個資料夾沒有圖片",
        confirm: "確認",
        nodesBack: "節點貼回玻璃邊緣",
        original: "恢復原本的景色",
        cancel: "取消",
        replace: "替換"
    }
}
