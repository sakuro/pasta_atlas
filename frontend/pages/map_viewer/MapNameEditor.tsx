import { createEffect, createSignal, Show } from "solid-js";
import { useToast } from "../../contexts/ToastContext";
import { errorKey, updateMapName } from "../../lib/api/client";
import { CountedTextField } from "../../components/CountedTextField";
import { MAP_NAME_RULE, validate } from "../../lib/text-rules";

interface MapNameEditorProps {
  ulid: string;
  initialName: string;
  canRename: boolean;
  onSave: (prev: string, next: string) => void;
}

export const MapNameEditor = (props: MapNameEditorProps) => {
  const { showToast } = useToast();
  const [displayName, setDisplayName] = createSignal(() => props.initialName);
  const [isEditing, setIsEditing] = createSignal(false);
  const [editValue, setEditValue] = createSignal("");
  const canSave = () => validate(MAP_NAME_RULE, editValue()).error === null;
  let inputEl: HTMLInputElement | undefined;

  // Ref callbacks run before the element is attached, where focus() has no effect;
  // the effect phase runs after the editor has been inserted into the document.
  createEffect(
    () => isEditing(),
    (editing) => {
      if (editing && inputEl) {
        inputEl.focus();
        inputEl.select();
      }
    }
  );

  // The session can end while the name is being edited; nothing could be saved after that, so the
  // editor goes back to showing the name.
  createEffect(
    () => props.canRename,
    (canRename) => {
      if (!canRename) setIsEditing(false);
    }
  );

  const startEdit = () => {
    setEditValue(displayName());
    setIsEditing(true);
  };

  const cancelEdit = () => setIsEditing(false);

  const saveEdit = async () => {
    if (!canSave()) return;
    const { data, error, response } = await updateMapName({
      path: { ulid: props.ulid },
      body: { display_name: editValue() },
    });
    if (data) {
      const prev = displayName();
      setDisplayName(data.display_name);
      setIsEditing(false);
      props.onSave(prev, data.display_name);
    } else if (response?.status === 422) {
      const key = errorKey(error);
      if (key) showToast(key, "danger");
    }
  };

  return (
    <Show
      when={isEditing()}
      fallback={
        <span
          style={{
            display: "flex",
            "align-items": "center",
            gap: "0.25rem",
            "min-width": 0,
            "flex-shrink": 1,
            "margin-right": "0.25rem",
          }}
        >
          <span
            class="is-size-7 has-text-weight-semibold"
            style={{ overflow: "hidden", "text-overflow": "ellipsis", "white-space": "nowrap", "min-width": 0 }}
          >
            {displayName()}
          </span>
          <Show when={props.canRename}>
            <button class="button is-small" onClick={startEdit} data-l10n-id="map-name-edit-button">
              <span class="icon is-small">
                <i class="fa-solid fa-pencil" />
              </span>
            </button>
          </Show>
        </span>
      }
    >
      <div style={{ "flex-shrink": 1, "min-width": 0, "margin-right": "0.25rem" }}>
        <CountedTextField
          rule={MAP_NAME_RULE}
          value={editValue()}
          onInput={(value) => setEditValue(value)}
          size="small"
          expanded={false}
          errorPlacement="overlay"
          onKeyDown={(e) => {
            // Enter and Escape also confirm or cancel an input method conversion. Safari sends that Enter after
            // compositionend with isComposing false, but with the keyCode 229 of composition events.
            if (e.isComposing || e.keyCode === 229) return;
            if (e.key === "Enter") void saveEdit();
            if (e.key === "Escape") cancelEdit();
          }}
          ref={(el) => {
            inputEl = el;
          }}
          style={{ "min-width": "8rem", "max-width": "20rem" }}
          after={
            <>
              <div class="control">
                <button
                  class="button is-small is-success"
                  onClick={() => void saveEdit()}
                  disabled={!canSave()}
                  data-l10n-id="map-name-save-button"
                >
                  <span class="icon is-small">
                    <i class="fa-solid fa-check" />
                  </span>
                </button>
              </div>
              <div class="control">
                <button class="button is-small" onClick={cancelEdit} data-l10n-id="map-name-cancel-button">
                  <span class="icon is-small">
                    <i class="fa-solid fa-xmark" />
                  </span>
                </button>
              </div>
            </>
          }
        />
      </div>
    </Show>
  );
};
