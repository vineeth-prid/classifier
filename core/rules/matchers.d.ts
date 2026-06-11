/**
 * Matchers
 *
 * Pure pattern matching implementations for the rule engine.
 * All functions are stateless, testable in Node, and return
 * MatchResult with contextual snippets for explainability.
 */
import type { RegexMatcher, KeywordMatcher, CompositeMatcher, MatchResult } from "./types";
/**
 * Match text against a regex pattern.
 * @param matcher - Regex matcher configuration
 * @param text - Document text to search
 * @returns MatchResult if minMatches threshold is met, else null
 */
export declare function matchRegex(matcher: RegexMatcher, text: string): MatchResult | null;
/**
 * Match text against a set of keywords.
 * @param matcher - Keyword matcher configuration
 * @param text - Document text to search
 * @returns MatchResult if any keyword is found, else null
 */
export declare function matchKeyword(matcher: KeywordMatcher, text: string): MatchResult | null;
/**
 * Registry of named custom matcher functions.
 */
export declare const customFunctionRegistry: Record<string, (text: string) => Array<{
    start: number;
    end: number;
}> | null>;
/**
 * Register a custom matcher function by name.
 */
export declare function registerCustomFunction(name: string, fn: (text: string) => Array<{
    start: number;
    end: number;
}> | null): void;
/**
 * Evaluate a composite matcher (all / any).
 * @param matcher - Composite matcher configuration
 * @param text - Document text to search
 * @param customFunctions - Optional override for function registry
 * @returns MatchResult if composition criteria are met, else null
 */
export declare function matchComposite(matcher: CompositeMatcher, text: string, customFunctions?: Record<string, (text: string) => Array<{
    start: number;
    end: number;
}> | null>): MatchResult | null;
/**
 * Validate a number string using the Luhn algorithm.
 * Used for detecting potential credit card numbers in documents.
 * @param cardNumber - String of digits (spaces/dashes ignored)
 * @returns true if the number passes Luhn validation
 */
export declare function luhnValidate(cardNumber: string): boolean;
/**
 * Validate a US API well number format.
 * API well numbers follow the pattern: 2-digit state code +
 * 3-digit county code + 5-digit well identifier (optionally
 * with a 2-digit directional sidetrack).
 * @param api - Potential API well number string
 * @returns true if format is valid
 */
export declare function wellApiNumberValidate(api: string): boolean;
//# sourceMappingURL=matchers.d.ts.map