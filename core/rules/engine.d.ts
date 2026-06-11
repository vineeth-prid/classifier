/**
 * Rule Engine
 *
 * Core classification engine that evaluates rules against document content.
 * Pure TypeScript — no Office.js dependencies. Testable in Node.
 *
 * Performance target: < 500ms for 100,000-character documents.
 */
import type { RuleSet, ClassificationResult, HostContext } from "./types";
/**
 * Evaluate all enabled rules in a rule set against document text.
 * Groups matches by label, applies policy (highest priority wins),
 * and returns the classification result.
 *
 * @param ruleSet - Complete rule set with labels, rules, and policies
 * @param documentText - Full text content of the document
 * @param hostContext - Optional host information (unused in v1 but reserved)
 * @returns Classification result with suggested label and matched rules
 */
export declare function evaluate(ruleSet: RuleSet, documentText: string, _hostContext?: HostContext): ClassificationResult;
//# sourceMappingURL=engine.d.ts.map