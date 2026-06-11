/**
 * StatusBar Component
 *
 * Footer status bar showing current classification state,
 * last scan time, and error messages.
 *
 * Graceful degradation: if the current label cannot be read
 * (e.g., the Office version does not support custom properties),
 * displays an info badge instead of crashing.
 *
 * Browser mode: shows "Browser Test Mode" in blue instead of
 * "Unsupported" in red when running outside Office.
 */
import * as React from "react";
export declare const StatusBar: React.FC;
//# sourceMappingURL=StatusBar.d.ts.map