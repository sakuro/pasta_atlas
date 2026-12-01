import { createSignal, For, onSettled } from "solid-js";

const browserTimezone = (): string => Intl.DateTimeFormat().resolvedOptions().timeZone;

const currentTimeInTz = (tz: string | null): string =>
  new Intl.DateTimeFormat("en", {
    timeZone: tz ?? browserTimezone(),
    hour: "2-digit",
    minute: "2-digit",
    hour12: false,
  }).format(new Date());

const groupTimezones = (identifiers: string[]): { region: string; timezones: string[] }[] => {
  const groups = new Map<string, string[]>();
  for (const tz of identifiers) {
    const region = tz.includes("/") ? tz.split("/")[0] : "Other";
    if (!groups.has(region)) groups.set(region, []);
    groups.get(region)!.push(tz);
  }
  return Array.from(groups, ([region, timezones]) => ({ region, timezones }));
};

// A timezone select with the current time in the selected timezone next to it.
export const TimezoneSelect = (props: {
  id: string;
  name: string;
  identifiers: string[];
  // null follows the browser's timezone.
  value: string | null;
  onChange: (value: string | null) => void;
}) => {
  // Bumped at each minute boundary so the clock stays current.
  const [minuteTick, setMinuteTick] = createSignal(0);
  const time = () => {
    minuteTick();
    return currentTimeInTz(props.value);
  };
  const updateTime = () => setMinuteTick((n) => n + 1);

  onSettled(() => {
    const now = new Date();
    const msUntilNextMinute = (60 - now.getSeconds()) * 1000 - now.getMilliseconds();
    let intervalId: ReturnType<typeof setInterval> | undefined;
    const timeoutId = setTimeout(() => {
      updateTime();
      intervalId = setInterval(updateTime, 60000);
    }, msUntilNextMinute);
    return () => {
      clearTimeout(timeoutId);
      clearInterval(intervalId);
    };
  });

  return (
    <div class="field has-addons mb-0">
      <div class="control">
        <div class="select">
          <select
            id={props.id}
            name={props.name}
            value={props.value ?? ""}
            onChange={(e) => props.onChange(e.currentTarget.value === "" ? null : e.currentTarget.value)}
          >
            <option value="" selected={props.value === null} data-l10n-id="edit-timezone-use-browser" />
            <For each={groupTimezones(props.identifiers)}>
              {(group) => (
                <optgroup label={group.region}>
                  <For each={group.timezones}>
                    {(tz) => (
                      <option value={tz} selected={tz === props.value}>
                        {tz}
                      </option>
                    )}
                  </For>
                </optgroup>
              )}
            </For>
          </select>
        </div>
      </div>
      <div class="control">
        <span class="button is-static">{time()}</span>
      </div>
    </div>
  );
};
