/**
 * Label Store
 *
 * Manages sensitivity label definitions and provides
 * label lookup, validation, and rule-set assembly.
 * Loads label and rule definitions from JSON files.
 */
import type { Label, Rule, RuleSet, Policy } from "../rules/types";
/** Load all label definitions from labels.json */
export declare function loadLabels(): Label[];
/** Load all rule definitions from rules.json */
export declare function loadRules(): Rule[];
/** Default policy configuration */
export declare const defaultPolicies: Policy;
/** Assemble a complete RuleSet from labels, rules, and default policies */
export declare function loadRuleSet(): RuleSet;
/** Look up a label by its UUID id */
export declare function getLabelById(id: string): Label | undefined;
/** Look up a label by its display name (case-insensitive) */
export declare function getLabelByName(name: string): Label | undefined;
//# sourceMappingURL=label-store.d.ts.map