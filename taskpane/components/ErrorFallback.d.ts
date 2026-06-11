/**
 * ErrorFallback Component
 *
 * Friendly error UI shown when the ErrorBoundary catches an uncaught error.
 * Displays the error message, diagnostic info, and recovery actions.
 */
import * as React from "react";
interface ErrorFallbackProps {
    error: Error | null;
    onReset: () => void;
}
export declare const ErrorFallback: React.FC<ErrorFallbackProps>;
export {};
//# sourceMappingURL=ErrorFallback.d.ts.map