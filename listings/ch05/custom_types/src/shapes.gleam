import gleam/float

// ANCHOR: shape
pub type Shape {
  Circle(radius: Float)
  Rectangle(width: Float, height: Float)
}

pub fn area(shape: Shape) -> Float {
  case shape {
    Circle(radius:) -> 3.14159 *. radius *. radius
    Rectangle(width:, height:) -> width *. height
  }
}

// ANCHOR_END: shape

// ANCHOR: describe
pub fn describe(shape: Shape) -> String {
  case shape {
    Circle(radius: 0.0) -> "a dot"
    Circle(..) -> "a circle"
    Rectangle(width:, height:) if width == height -> "a square"
    Rectangle(..) -> "a rectangle"
  }
}

// ANCHOR_END: describe

pub fn scale(shape: Shape, factor: Float) -> Shape {
  case shape {
    Circle(radius:) -> Circle(radius: radius *. factor)
    Rectangle(width:, height:) ->
      Rectangle(width: width *. factor, height: height *. factor)
  }
}

pub fn rounded_area(shape: Shape) -> Int {
  float.round(area(shape))
}
