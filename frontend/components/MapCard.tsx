import { Show } from "solid-js";
import type { MapSummary } from "../lib/api/client";
import { Avatar } from "./Avatar";
import { FormattedDateTime } from "./FormattedDateTime";
import { MapInfoButton } from "./MapInfoButton";
import { ShareButtons } from "./ShareButtons";

export const MapCard = (props: { map: MapSummary }) => {
  const mapHref = () => `/maps/${props.map.ulid}`;
  // An author without a public page has no name to link to.
  const userHref = () => (props.map.user_name === null ? undefined : `/@${props.map.user_name}`);

  return (
    <div class="card">
      <div class="card-image">
        <figure class="image is-square">
          <a href={mapHref()}>
            <img src={props.map.thumbnail_url} alt={props.map.display_name} />
          </a>
        </figure>
      </div>
      <div class="card-content">
        <div class="media">
          <div class="media-left">
            <Show when={userHref()} keyed fallback={<Avatar url={props.map.author_avatar_url} size={32} />}>
              {(href) => (
                <a href={href}>
                  <Avatar url={props.map.author_avatar_url} size={32} />
                </a>
              )}
            </Show>
          </div>
          <div class="media-content">
            <p class="title is-6">
              <a href={mapHref()}>{props.map.display_name}</a>
            </p>
            <p class="subtitle is-7">
              <Show when={userHref()} keyed fallback={props.map.author_display_name}>
                {(href) => <a href={href}>{props.map.author_display_name}</a>}
              </Show>
            </p>
            <p class="is-size-7 has-text-grey">
              <FormattedDateTime dateTime={props.map.updated_at} />
            </p>
          </div>
        </div>
      </div>
      <footer class="card-footer">
        <div class="card-footer-item" style={{ gap: "0.5rem" }}>
          <MapInfoButton metadataUrl={props.map.metadata_url} />
          <ShareButtons mapPath={mapHref()} mapName={props.map.display_name} />
        </div>
      </footer>
    </div>
  );
};
