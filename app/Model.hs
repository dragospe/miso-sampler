{-# LANGUAGE TemplateHaskell #-}
module Model (Model(..), HigherOrLower (..), mkModel, letterToGuess, gen, gameOver, lettersGuessed, higherOrLower, date, guesses, letters) where

import Data.Time
import Miso.Lens.TH
import System.Random
import System.Random.Stateful
import Control.Monad.Trans (lift)

data HigherOrLower = Higher | Lower | NotALetter
  deriving stock (Eq, Show)

data Model = Model {
  _letterToGuess :: Char,
  _date :: Day,
  _higherOrLower :: Maybe HigherOrLower,
  _lettersGuessed :: String,
  _gameOver :: Bool,
  _guesses :: Integer,
  _gen :: StdGen}
  deriving stock (Eq, Show)

makeLenses ''Model

letters :: String
letters = "abcdefghijklmnopqrstuvwxyz"

{- |
 Make the model using an initial random number generator.
-}
mkModel :: StdGen ->  IO (Model)
mkModel gen0 =
  let
    stateRes :: IO ((Char, Day), StdGen)
    stateRes =  runStateGenT gen0 $ \gen' -> do
      secretLetter <-  ((Prelude.!!) letters) <$> uniformRM (0, 25) gen'
      zt <- lift $ getZonedTime
      let
        today = localDay $  zonedTimeToLocalTime zt
      pure (secretLetter, today)
  in
    do
      ((secretLetter, today), gen1) <- stateRes
      pure $ Model {
        _letterToGuess = secretLetter,
        _date = today,
        _higherOrLower = Nothing,
        _lettersGuessed = "",
        _gameOver = False,
        _guesses = 0,
        _gen = gen1
         }
