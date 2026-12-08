local ls = require("luasnip")
local s = ls.snippet
local i = ls.insert_node
local fmt = require("luasnip.extras.fmt").fmt

return {
  -- Triggered by typing 'snip::svelte-component' and expanding
  s(
    "snip::svelte-component",
    fmt(
[[
<script lang="ts">
	interface Props {{
		{}
	}}

	let {{ {} }}: Props = $props();
</script>

<div>
	{}
</div>

<style>
	{}
</style>
]],
      {
        i(1, "// props"),
        i(2),
        i(3, "<!-- content -->"),
        i(0),
      }
    )
  ),
}
