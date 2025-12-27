-----------------------------------------------------------------------------
{-# LANGUAGE CPP               #-}
{-# LANGUAGE LambdaCase        #-}
{-# LANGUAGE OverloadedStrings #-}
-----------------------------------------------------------------------------
module Main where
-----------------------------------------------------------------------------

import           Language.Javascript.JSaddle (liftJSM)
import           Miso
import           Miso.Html.Element as H
import           Miso.Html.Property as P
import qualified Miso.CSS as CSS
import Miso.Canvas as C
import qualified Miso.CSS.Color as Color

type Model = ()
type Action = () 

#ifdef WASM
#ifndef INTERACTIVE
foreign export javascript "hs_start" main :: IO ()
#endif
#endif
-----------------------------------------------------------------------------
main :: IO ()
#ifdef INTERACTIVE
main = reload (startApp app)
#else
main = run (startApp app)
#endif
-----------------------------------------------------------------------------
app :: App Model Action
app = (component () updateModel viewModel)
  { events = pointerEvents
  , styles = []
  }
-----------------------------------------------------------------------------
updateModel :: Action -> Transition Model Action
updateModel () = pure () 
-----------------------------------------------------------------------------
viewModel :: Model -> View Model Action
viewModel _x = H.div_
  [ CSS.style_ [CSS.position "absolute", CSS.top "50px", CSS.left "50px"]]
  [ mount canvasComp ]


canvasComp :: Component parent () Action 
canvasComp = component () (const (pure ())) (const myCanvas)

myCanvas :: View Model Action
myCanvas = C.canvas [P.width_ "500", P.height_ "300"] initCanvas drawCanvas

initCanvas :: DOMRef -> Canvas Image
initCanvas _ = liftJSM $ newImage "miso.png"

drawCanvas :: Image -> Canvas ()
drawCanvas misoImg = do 
  -- background
  fillStyle $ C.color $ Color.hex "ffffaa"
  fillRect (0, 0, 500, 300)

  -- text
  fillStyle $ C.color $ Color.hex "000000"
  font "20px Sans-Serif"
  textBaseline C.TextBaselineTop
  fillText ("Hello world", 195, 80)
  
  -- image
  drawImage (misoImg, 160, 130) 

