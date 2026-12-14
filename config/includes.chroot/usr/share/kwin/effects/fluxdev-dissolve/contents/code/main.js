// FluxDev Dissolve — windows turn to purple particles and fade out on
// close, assemble from particles on open. UNTESTED until VM boot.
// Structure follows the KWin scripted shader-effect pattern
// (Burn-My-Windows / KWin test effect, GPL-3.0).
"use strict";

const blacklist = [
    "ksmserver ksmserver",
    "ksmserver-logout-greeter ksmserver-logout-greeter",
    "ksplashqml ksplashqml",
    "spectacle org.kde.spectacle"
];

class FluxDevDissolve {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.cleanupForcedRoles.bind(this));
        effects.windowAdded.connect(this.slotWindowAdded.bind(this));
        effects.windowClosed.connect(this.slotWindowClosed.bind(this));
        effects.windowDataChanged.connect(this.slotWindowDataChanged.bind(this));
        this.shader = effect.addFragmentShader(Effect.MapTexture, "fluxdev-dissolve.frag");
        this.loadConfig();
    }

    loadConfig() {
        this.duration = animationTime(effect.readConfig("Duration", 850));
    }

    static shouldAnimateWindow(window) {
        if (window.windowClass == "plasmashell plasmashell"
            || window.windowClass == "plasmashell org.kde.plasmashell") {
            return window.hasDecoration;
        }
        if (!window.hasDecoration && window.onAllDesktops) {
            return false;
        }
        if (blacklist.indexOf(window.windowClass) != -1) {
            return false;
        }
        if (window.hasDecoration) {
            return true;
        }
        if (window.popupWindow) {
            return false;
        }
        if (window.lockScreen || window.outline) {
            return false;
        }
        if (!window.managed) {
            return false;
        }
        return window.normalWindow || window.dialog;
    }

    setupForcedRoles(window) {
        window.setData(Effect.WindowForceBackgroundContrastRole, true);
        window.setData(Effect.WindowForceBlurRole, true);
    }

    cleanupForcedRoles(window) {
        window.setData(Effect.WindowForceBackgroundContrastRole, null);
        window.setData(Effect.WindowForceBlurRole, null);
    }

    slotWindowAdded(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        if (!FluxDevDissolve.shouldAnimateWindow(window)) {
            return;
        }
        if (!window.visible) {
            return;
        }
        if (effect.isGrabbed(window, Effect.WindowAddedGrabRole)) {
            return;
        }
        this.setupForcedRoles(window);
        effect.setUniform(this.shader, "uForOpening", 1.0);
        window.fluxInAnimation = animate({
            window: window,
            curve: QEasingCurve.Linear,
            duration: this.duration,
            animations: [
                {
                    type: Effect.ShaderUniform,
                    fragmentShader: this.shader,
                    uniform: "uProgress",
                    from: 0.0,
                    to: 1.0
                },
                {
                    // Smooth zoom-in, no bounce (bounce is resize/taskbar only).
                    type: Effect.Scale,
                    curve: QEasingCurve.OutCubic,
                    from: { value1: 0.90, value2: 0.90 },
                    to: { value1: 1.0, value2: 1.0 }
                },
                {
                    type: Effect.Opacity,
                    curve: QEasingCurve.OutCubic,
                    from: 0.0,
                    to: 1.0
                }
            ]
        });
    }

    slotWindowClosed(window) {
        if (effects.hasActiveFullScreenEffect) {
            return;
        }
        if (!FluxDevDissolve.shouldAnimateWindow(window)) {
            return;
        }
        if (!window.visible || window.skipsCloseAnimation) {
            return;
        }
        if (effect.isGrabbed(window, Effect.WindowClosedGrabRole)) {
            return;
        }
        if (window.fluxInAnimation) {
            cancel(window.fluxInAnimation);
            delete window.fluxInAnimation;
        }
        this.setupForcedRoles(window);
        effect.setUniform(this.shader, "uForOpening", 0.0);
        window.fluxOutAnimation = animate({
            window: window,
            curve: QEasingCurve.Linear,
            duration: this.duration,
            animations: [
                {
                    type: Effect.ShaderUniform,
                    fragmentShader: this.shader,
                    uniform: "uProgress",
                    from: 0.0,
                    to: 1.0
                },
                {
                    // Slight shrink as it dissolves, lerping down.
                    type: Effect.Scale,
                    curve: QEasingCurve.InCubic,
                    from: { value1: 1.0, value2: 1.0 },
                    to: { value1: 0.96, value2: 0.96 }
                },
                {
                    type: Effect.Opacity,
                    curve: QEasingCurve.InCubic,
                    from: 1.0,
                    to: 0.0
                }
            ]
        });
    }

    slotWindowDataChanged(window, role) {
        if (role == Effect.WindowAddedGrabRole) {
            if (window.fluxInAnimation && effect.isGrabbed(window, role)) {
                cancel(window.fluxInAnimation);
                delete window.fluxInAnimation;
                this.cleanupForcedRoles(window);
            }
        } else if (role == Effect.WindowClosedGrabRole) {
            if (window.fluxOutAnimation && effect.isGrabbed(window, role)) {
                cancel(window.fluxOutAnimation);
                delete window.fluxOutAnimation;
                this.cleanupForcedRoles(window);
            }
        }
    }
}

new FluxDevDissolve();
