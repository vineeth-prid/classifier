/**
 * Office Helpers
 *
 * Common Office.js utility functions used across the add-in.
 * Wraps Word.run and PowerPoint.run with typed error handling.
 */
/** Application-level error wrapping an Office.js failure */
export declare class OfficeRuntimeError extends Error {
    /** Office error code (e.g. "InvalidArgument", "GeneralException") */
    code: string;
    /** Original OfficeExtension.Error for debugging */
    originalError: unknown;
    constructor(message: string, code: string, originalError: unknown);
}
/**
 * Wrap Word.run with error handling.
 * Catches OfficeExtension errors and re-throws as typed OfficeRuntimeError.
 *
 * @param fn - Async function receiving a Word.RequestContext
 * @returns The value returned by fn
 */
export declare function wrapWordRun<T>(fn: (ctx: Word.RequestContext) => Promise<T>): Promise<T>;
/**
 * Wrap PowerPoint.run with error handling.
 * Catches OfficeExtension errors and re-throws as typed OfficeRuntimeError.
 *
 * @param fn - Async function receiving a PowerPoint.RequestContext
 * @returns The value returned by fn
 */
export declare function wrapPowerPointRun<T>(fn: (ctx: PowerPoint.RequestContext) => Promise<T>): Promise<T>;
//# sourceMappingURL=office-helpers.d.ts.map