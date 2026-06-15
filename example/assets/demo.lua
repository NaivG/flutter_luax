-- Sample Lua UI for the flutter_luax example app.
-- Two top-level functions, swapped at runtime via the FAB.

function getContent()
  return Scaffold:new({
    appBar = AppBar:new({ title = Text:new("flutter_luax demo") }),
    body = Container:new({
      padding   = 16,
      alignment = 4,  -- Alignment.center
      color     = 0xFF101820,
      child = Column:new({
        mainAxisAlign  = MainAxisAlign.center,
        crossAxisAlign = CrossAxisAlign.center,
        children = {
          Text:new("Built from Lua"),
          Container:new({ height = 12 }),  -- spacer
          ElevatedButton:new({
            onPressed = function()
              flutter.debugPrint("ElevatedButton tapped")
            end,
            child = Text:new("Tap me"),
          }),
        },
      }),
    }),
  })
end

function getContentAlt()
  return ListView:new({
    children = {
      Text:new("Item 1"),
      Text:new("Item 2"),
      Text:new("Item 3"),
      Text:new("Item 4"),
      Text:new("Item 5"),
    },
  })
end
