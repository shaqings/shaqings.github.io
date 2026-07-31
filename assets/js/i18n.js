(function () {
    "use strict";

    var STORAGE_KEY = "academic-homepage-language";
    var root = document.documentElement;

    function normalizedLanguage(language) {
        return language === "en" ? "en" : "zh-CN";
    }

    function updateLocalizedAttributes(language) {
        var suffix = language === "en" ? "En" : "Zh";

        document.querySelectorAll("[data-title-zh]").forEach(function (element) {
            var localizedTitle = element.dataset["title" + suffix] || "";
            element.setAttribute("title", localizedTitle);
            if (element.hasAttribute("data-original-title")) {
                element.setAttribute("data-original-title", localizedTitle);
            }
        });

        document.querySelectorAll("[data-alt-zh]").forEach(function (element) {
            element.setAttribute("alt", element.dataset["alt" + suffix] || "");
        });

        document.querySelectorAll("[data-content-zh]").forEach(function (element) {
            element.setAttribute("content", element.dataset["content" + suffix] || "");
        });
    }

    function applyLanguage(language, remember) {
        var nextLanguage = normalizedLanguage(language);
        var isEnglish = nextLanguage === "en";

        root.setAttribute("data-lang", nextLanguage);
        root.lang = nextLanguage;
        document.title = isEnglish
            ? root.dataset.documentTitleEn
            : root.dataset.documentTitleZh;

        document.querySelectorAll("[data-language-toggle]").forEach(function (button) {
            var label = isEnglish ? "切换到中文" : "Switch to English";
            button.setAttribute("aria-label", label);
            button.setAttribute("title", label);
            button.setAttribute("aria-pressed", isEnglish ? "true" : "false");
        });

        updateLocalizedAttributes(nextLanguage);

        if (remember) {
            try {
                localStorage.setItem(STORAGE_KEY, nextLanguage);
            } catch (error) {}
        }
    }

    function initializeLanguageSwitch() {
        applyLanguage(root.getAttribute("data-lang"), false);

        document.addEventListener("click", function (event) {
            var button = event.target.closest("[data-language-toggle]");
            if (!button) {
                return;
            }

            var nextLanguage = root.getAttribute("data-lang") === "en" ? "zh-CN" : "en";
            applyLanguage(nextLanguage, true);
        });
    }

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", initializeLanguageSwitch);
    } else {
        initializeLanguageSwitch();
    }
})();
