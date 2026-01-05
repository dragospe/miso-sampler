-----------------------------------------------------------------------------
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE CPP #-}

-----------------------------------------------------------------------------
module Main where

-----------------------------------------------------------------------------

import Data.List
import Control.Monad.Primitive (PrimMonad)
import Control.Monad.Trans (lift, liftIO)
import Data.Char (toLower, chr)
import Data.Map.Strict as M
import Miso (events, KeyCode (KeyCode), Effect, reload, startApp, component, keyboardEvents, get)
import qualified Miso.CSS.Color as Color
import Miso.Canvas qualified as C
import Miso.Html.Property qualified as P
import Miso.Lens (lens, (%=), Lens, view, set, (.=), (+=))
import System.Random( StdGen, getStdGen )
import Miso.Lens.TH
import Data.Time (Day)
import Model

#ifdef WASM
#ifndef INTERACTIVE
foreign export javascript "hs_start" main :: IO ()
#endif
#endif
-----------------------------------------------------------------------------
main :: IO ()
#ifdef INTERACTIVE
main = reload $ do
#else
main = run $ do
#endif
  gen <- getStdGen
  model <- liftIO $ mkModel gen
  startApp (component model updateModel viewModel) {
    events = keyboardEvents
                                                       }

-----------------------------------------------------------------------------

message :: String
message = "Guess The Letter from 'a' (lower) to 'z' (higher)"


data Action = ActionKeyDown (KeyCode)



updateModel :: Action -> Effect parent Model Action
updateModel (ActionKeyDown (KeyCode keyDown)) =
  let
    letterPressed :: Char
    letterPressed = toLower . chr $ keyDown
  in
    do
      model <- get
      guesses += 1
      -- TODO: Use vector instead
      lettersGuessed %= \previousGuesses -> previousGuesses ++ [letterPressed]
      if (letterPressed == view letterToGuess model)
      then gameOver .= True
      else
        let
            letterIndex :: Maybe Int
            letterIndex = elemIndex letterToGuess letters

            guessIndex :: Maybe Int
            guessIndex = elemIndex letterPressed letters
        in
            case guessIndex of
                Nothing -> NotALetter
                Just i -> if guessIndex > letterIndex then Just Lower else Just Higher

viewModel = _
