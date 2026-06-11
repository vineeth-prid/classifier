/**
 * Rule Engine Types
 *
 * TypeScript interfaces and type definitions for the classification system.
 * Defines labels, matchers, rules, policies, and result types.
 */
/** Sensitivity label definition */
export interface Label {
    /** Unique identifier for the label */
    id: string;
    /** Human-readable name */
    name: string;
    /** Priority level — higher wins when highestWins policy is set */
    priority: number;
    /** CSS color for UI display */
    color: string;
    /** Text to insert in document header */
    headerText: string;
    /** Text to insert in document footer */
    footerText: string;
    /** Watermark text (if applicable) */
    watermark: string;
    /** MIP labeling method: 'Standard' | 'custom' | 'native' */
    msipMethod: "Standard" | "custom" | "native";
}
/** Base interface for all matchers */
interface BaseMatcher {
    /** Matcher type discriminator */
    type: string;
}
/** Regex-based matcher */
export interface RegexMatcher extends BaseMatcher {
    type: "regex";
    /** Regular expression pattern string */
    pattern: string;
    /** Regex flags (e.g. 'gi') */
    flags?: string;
    /** Minimum number of matches required */
    minMatches?: number;
}
/** Keyword-based matcher */
export interface KeywordMatcher extends BaseMatcher {
    type: "keyword";
    /** Keywords or phrases to search for */
    values: string[];
    /** Whether matching is case-sensitive */
    caseSensitive?: boolean;
    /** Search scope: 'paragraph' | 'document' */
    scope?: "paragraph" | "document";
}
/** Composite matcher that combines other matchers */
export interface CompositeMatcher extends BaseMatcher {
    type: "composite";
    /** Composition operator */
    operator: "all" | "any";
    /** Child matchers to evaluate */
    matchers: Matcher[];
}
/** Function-based matcher (resolved by name at runtime) */
export interface FunctionMatcher extends BaseMatcher {
    type: "function";
    /** Registered function name */
    functionName: string;
}
/** Discriminated union of all matcher types */
export type Matcher = RegexMatcher | KeywordMatcher | CompositeMatcher | FunctionMatcher;
/** Classification rule definition */
export interface Rule {
    /** Unique rule identifier */
    id: string;
    /** Human-readable description */
    description: string;
    /** ID of the label this rule applies */
    labelId: string;
    /** Oil & gas category (e.g. 'reserves', 'hse') */
    category: string;
    /** Matcher that determines if rule fires */
    match: Matcher;
    /** Whether rule is active */
    enabled: boolean;
}
/** Classification policy settings */
export interface Policy {
    /** Label ID to use when no rules match */
    defaultLabel: string;
    /** Whether labeling is mandatory before save */
    mandatoryLabeling: boolean;
    /** Whether user can downgrade from suggested label */
    allowDowngrade: boolean;
    /** Whether downgrade requires justification */
    downgradeJustificationRequired: boolean;
    /** If true, highest priority label wins; otherwise first match wins */
    highestWins: boolean;
}
/** Complete rule set containing labels, rules, and policies */
export interface RuleSet {
    /** Schema version for forward compatibility */
    schemaVersion: string;
    /** Available labels */
    labels: Label[];
    /** Classification rules */
    rules: Rule[];
    /** Policy configuration */
    policies: Policy;
}
/** Result of applying a single rule to document text */
export interface MatchResult {
    /** ID of the rule that produced this result */
    ruleId: string;
    /** Matched text snippets with surrounding context */
    matchedSnippets: string[];
    /** Total number of matches found */
    matchCount: number;
    /** Location hints (line/paragraph indices where applicable) */
    location: number[];
}
/** Final classification output from the engine */
export interface ClassificationResult {
    /** The selected label (or default) */
    suggestedLabel: Label;
    /** All rules that matched, with their results */
    matchedRules: {
        rule: Rule;
        result: MatchResult;
    }[];
    /** Confidence score 0–1 based on match strength */
    confidence: number;
}
/** Optional host context passed to the engine */
export interface HostContext {
    /** 'Word' | 'PowerPoint' */
    host: string;
    /** Document name for audit logging */
    documentName?: string;
}
export {};
//# sourceMappingURL=types.d.ts.map