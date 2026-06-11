/**
 * App Component
 *
 * Root React component for the task pane application.
 * Provides global state (current label, scan results, errors)
 * and renders the classification panel and status bar.
 *
 * The entire app is wrapped in an ErrorBoundary that catches any
 * uncaught render or Office.js errors and displays a friendly recovery UI.
 */
import * as React from "react";
import type { ClassificationResult } from "../core/rules/types";
import type { CurrentLabelInfo } from "../core/classification/reader";
/** Runtime mode: office (inside Word/PPT) or browser (standalone) */
export type AppMode = "office" | "browser";
/** Global app state */
export interface AppState {
    /** Currently applied label (null if none) */
    currentLabel: CurrentLabelInfo | null;
    /** Last scan result */
    scanResult: ClassificationResult | null;
    /** Whether a scan/classification is in progress */
    isScanning: boolean;
    /** Whether a label application is in progress */
    isApplying: boolean;
    /** Error message to display */
    error: string | null;
    /** Toast notification message */
    toast: string | null;
    /** Runtime mode — 'office' when in Word/PPT, 'browser' when standalone */
    mode: AppMode;
    /** Text pasted into the browser test textarea (browser mode only) */
    browserText: string;
}
/** React context for app state */
export declare const AppContext: React.Context<{
    state: AppState;
    dispatch: React.Dispatch<AppAction>;
}>;
/** Actions that can mutate app state */
export type AppAction = {
    type: "SET_CURRENT_LABEL";
    payload: CurrentLabelInfo | null;
} | {
    type: "SET_SCAN_RESULT";
    payload: ClassificationResult | null;
} | {
    type: "SET_SCANNING";
    payload: boolean;
} | {
    type: "SET_APPLYING";
    payload: boolean;
} | {
    type: "SET_ERROR";
    payload: string | null;
} | {
    type: "SET_TOAST";
    payload: string | null;
} | {
    type: "SET_MODE";
    payload: AppMode;
} | {
    type: "SET_BROWSER_TEXT";
    payload: string;
} | {
    type: "CLEAR_ALL";
};
/** App wrapped in ErrorBoundary for production resilience */
export declare const AppWithBoundary: React.FC;
export default AppWithBoundary;
//# sourceMappingURL=App.d.ts.map