pragma Singleton
import Quickshell
import QtQuick

// 화면 언어 (설정 → 화면 · 밝기 → 화면 언어).  한국어 · 日本語 · English.
// 목소리 언어(설정 → 소리 → 목소리 언어, 한국어/일본어)와는 따로다.
//
// 쓰는 법: 글자는 한국어 원문을 그대로 키로 쓴다.
//   Tr.t("저장")                              번역표(TrEn / TrJa)에 있으면 번역, 없으면 한국어 그대로
//   Tr.f("{n}분 전", { n: 5 })                 {이름} 자리를 값으로 채운다 (낱말 순서가 언어마다 달라서 글을 이어 붙이지 않는다)
// 새 글자를 넣으면 TrEn.qml · TrJa.qml 에 같은 키로 번역을 더할 것 (빠지면 한국어로 보일 뿐 고장나지는 않는다).
// 값은 Arona.qml 이 설정(uiLang)에서 넣는다.
Singleton {
    id: tr
    property string lang: "ko"      // "ko" | "ja" | "en"
    readonly property var langs: [
        { id: "ko", name: "한국어" }, { id: "ja", name: "日本語" },
        { id: "en", name: "English" }
    ]
    // Gemini 에게 "이 언어로 답해"라고 알려 줄 때 쓰는 이름 (프롬프트는 한국어로 쓰여 있다)
    readonly property string promptLang: ({ ko: "한국어", ja: "일본어", en: "영어" })[lang] || "한국어"

    TrEn { id: en }
    TrJa { id: ja }

    function t(s) {
        const d = lang === "en" ? en.d : lang === "ja" ? ja.d : null
        return d && Object.prototype.hasOwnProperty.call(d, s) ? d[s] : s
    }
    function f(s, a) { return t(s).replace(/\{(\w+)\}/g, (m, k) => a && a[k] !== undefined ? a[k] : m) }

    // 날짜: "12월 20일 일요일" / "Sunday, December 20" / "12月20日 日曜日"
    function dateLong(d) {
        if (lang === "en") return Qt.locale("en_US").toString(d, "dddd, MMMM d")
        if (lang === "ja") return Qt.locale("ja_JP").toString(d, "M月d日 dddd")
        return (d.getMonth() + 1) + "월 " + d.getDate() + "일 " + "일월화수목금토"[d.getDay()] + "요일"
    }
    function weekday(d) {
        if (lang === "en") return Qt.locale("en_US").toString(d, "dddd")
        if (lang === "ja") return Qt.locale("ja_JP").toString(d, "dddd")
        return "일월화수목금토"[d.getDay()] + "요일"
    }
}
