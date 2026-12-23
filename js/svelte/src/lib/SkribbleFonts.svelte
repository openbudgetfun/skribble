<!--
  @component
  skribble's lettering, ready for the first frame. Place it once, in the root
  layout. It adds to `<svelte:head>` a local fallback scaled to take up
  exactly the room skribble Noto does, so text never moves, and a script
  that adds the Latin core of skribble Noto from bytes embedded in the page
  while the head is parsed, so a server-rendered first frame is already
  lettered by hand. Letter text with `skribbleFontStack`.

  ```svelte
  <SkribbleFonts fontUrl="/fonts/SkribbleNoto-Regular.ttf" />
  ```
-->
<script lang="ts">
  import { skribbleFontHead } from "@skribble.dev/rough/font";

  interface Props {
    /**
     * The full skribble Noto on your own server, for characters outside the
     * inline Latin core, such as ü or ł.
     */
    fontUrl?: string;
    /** A Content Security Policy nonce for the inline script and style. */
    nonce?: string;
  }

  let { fontUrl, nonce }: Props = $props();

  const head = $derived(
    skribbleFontHead({
      ...(fontUrl === undefined ? {} : { fontUrl }),
      ...(nonce === undefined ? {} : { nonce }),
    }),
  );
</script>

<svelte:head>
  {@html head}
</svelte:head>
