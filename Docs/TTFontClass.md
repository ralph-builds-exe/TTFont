*Document Written By: Ralph Desir*

### Description

2D Renderering object for true type fonts.

### Ancestors

+ `Object`

### Class Methods

+ [`TTFont.new`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition)

### Instance Methods

+ [`font.update`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-1)
+ [`font.dest`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-2)
+ [`font.color`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-3)
+ [`font.center`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-4)

### Properties

+ [`font.angle`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-5)
+ [`font.flip`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-6)
+ [`font.blend`](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/TTFontClass.md#definition-7)

---

### Definition

```ruby
TTFont.new path, str, ptsize
```

Get an instance of the `TTFont` object.

### Return

`TTFont`

---

### Definition

```ruby
font.update
```

Advance the font state. As a general rule this is done once per-frame.

### Return

`nil`

---

### Definition

```ruby
font.dest
```

Get the font's destination rect(i.e. where it gets drawn on the screen).

### Return

`Rect`

---

### Definition

```ruby
font.color
```

Get the font's RGBA values.

### Return

`Color`

---

### Definition

```ruby
font.center
```

Get a position located on the font itself.

Common Values:
| Point  | X  | Y  |
|---------|---------|---------|
| Top-left | 0 | 0 |
| Top-middle | w / 2 | 0 |
| Top-right | w | 0 |
| Middle-left | 0 | h / 2 |
| Middle-middle | w / 2 | h / 2 |
| Middle-right | w | h / 2 |
| Bottom-left | 0 | h |
| Bottom-middle | w / 2 | h |
| Bottom-right | w | h |

### Return

`Point`

---

### Definition

```ruby
font.angle
font.angle = value
```

Performs a rotations.

### Return

`Float`

---

### Definition

```ruby
font.flip
font.flip = value
```

Perform as flip transformation on the `Image`.

These are the values, they're pretty self-explanatory:

+ `Renderer::FLIP_NONE`
    + Kind: `Integer`
+ `Renderer::FLIP_HORZ`
    + Kind: `Integer`
+ `Renderer::FLIP_VERT`
    + Kind: `Integer`

### Return

`Integer`

---

### Definition

```ruby
font.blend
font.blend = value
```

Set the font's blend mode.

Here are the values used with this:

+ `Renderer::BLEND_NONE`
    + Kind: `Integer`
+ `Renderer::BLEND_ALPHA`
    + Kind: `Integer`
+ `Renderer::BLEND_ADD`
    + Kind: `Integer`
+ `Renderer::BLEND_MULTIPLY`
    + Kind: `Integer`

### Return

`Integer`
