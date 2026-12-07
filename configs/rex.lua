-- Cmd+Shift+[ and Cmd+Shift+] already switch tabs in Rex.
rex.bind("cmd+alt+g", "client.find.previous")
rex.bind("cmd+b", "client.sidebar.toggle")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: f49552ee7f638a32
dofile("/Users/madeleine.ostoja/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/opt/homebrew/bin/leaf" } })
-- open: idle
-- <<< leaf <<<
