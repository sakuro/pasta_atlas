import { createMemo, createUniqueId, omit } from "solid-js";
import type { JSX } from "@solidjs/web";
import { type TextRule, validate } from "../lib/text-rules";
import "./CountedTextField.css";

type InputAttributes = Omit<JSX.InputHTMLAttributes<HTMLInputElement>, "value" | "onInput" | "type" | "class" | "dir">;

export type CountedTextFieldProps = InputAttributes & {
  rule: TextRule;
  value: string;
  onInput: (value: string) => void;
  size?: "small";
  // Whether the input takes the free width of the field; true unless given.
  expanded?: boolean;
  // Addons around the input, each wrapped in a .control by the caller.
  before?: JSX.Element;
  after?: JSX.Element;
  // Message id of the help shown while there is no error.
  help?: string;
  // "overlay" floats the error over what follows the field instead of pushing it down.
  errorPlacement?: "below" | "overlay";
};

export const CountedTextField = (props: CountedTextFieldProps) => {
  const inputProps = omit(
    props,
    "rule",
    "value",
    "onInput",
    "size",
    "expanded",
    "before",
    "after",
    "help",
    "errorPlacement"
  );
  const result = createMemo(() => validate(props.rule, props.value));
  // The blank error is left to the disabled submit button, so an untouched field shows no error.
  const shownError = () => (result().error === props.rule.blankError ? null : result().error);
  const descriptionId = createUniqueId();
  const described = () => shownError() !== null || props.help !== undefined;

  return (
    <div class="counted-text-field">
      <div class="field has-addons mb-0">
        {props.before}
        <div class={["control", { "is-expanded": props.expanded ?? true }]}>
          <input
            {...inputProps}
            class={["input", { "is-small": props.size === "small", "is-danger": shownError() !== null }]}
            type="text"
            dir="auto"
            aria-invalid={shownError() !== null ? "true" : undefined}
            aria-describedby={described() ? descriptionId : undefined}
            value={props.value}
            onInput={(e) => props.onInput(e.currentTarget.value)}
          />
        </div>
        <div class="control">
          <span
            class={[
              "button is-static",
              { "is-small": props.size === "small" },
              result().error === props.rule.tooLongError ? "has-text-danger" : "has-text-grey-light",
            ]}
          >
            {result().count} / {props.rule.limit}
          </span>
        </div>
        {props.after}
      </div>
      {shownError() ? (
        <p
          id={descriptionId}
          class={["help is-danger", { "is-floating": props.errorPlacement === "overlay" }]}
          data-l10n-id={shownError()}
        />
      ) : props.help ? (
        <p id={descriptionId} class="help" data-l10n-id={props.help} />
      ) : null}
    </div>
  );
};
