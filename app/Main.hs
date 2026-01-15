{-# LANGUAGE RecordWildCards #-}

module Main where

import Control.Monad (void)
import Data.Text qualified as T
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Char (alphaNumChar, char, string)
import Text.Megaparsec.Char.Lexer (decimal)

type Parser = Parsec Void T.Text

main :: IO ()
main = putStr "hello World"

-- the goal is to parse URIs of the form
-- scheme:[//[user:password@]host[:port]][/]path[?query][#fragment]

data Uri = Uri
    { uriScheme :: Scheme
    , uriAuthority :: Maybe Authority
    , uriPath :: FilePath
    , uriQueryParams :: Maybe [QueryParams]
    , uriFragment :: Maybe String
    }
    deriving (Eq, Show)

data Scheme
    = SchemeData
    | SchemeFile
    | SchemeFtp
    | SchemeHttp
    | SchemeHttps
    | SchemeIrc
    | SchemeMailto
    deriving (Eq, Show)

type QueryParams = (String, String)

data Authority = Authority
    { authUser :: Maybe (T.Text, T.Text)
    , authHost :: T.Text
    , authPort :: Maybe Int
    }
    deriving (Eq, Show)

pScheme :: Parser Scheme
pScheme =
    choice
        [ SchemeData <$ string "data"
        , SchemeFile <$ string "file"
        , SchemeFtp <$ string "ftp"
        , SchemeHttps <$ string "https"
        , SchemeHttp <$ string "http"
        , SchemeIrc <$ string "irc"
        , SchemeMailto <$ string "mailto"
        ]

pAuthority :: Parser Authority
pAuthority = do
    void (string "//")
    authUser <- optional . try $ do
        user <- T.pack <$> some alphaNumChar <?> "username"
        void (char ':')
        password <- T.pack <$> some alphaNumChar <?> "password"
        void (char '@')
        pure (user, password)
    authHost <- T.pack <$> some (alphaNumChar <|> char '.') <?> "hostname"
    authPort <- optional (char ':' *> label "port number" decimal) <?> "port number"
    pure Authority{..}

pPath :: Parser FilePath
pPath = some (alphaNumChar <|> char '/' <|> char '.') <?> "path"

pQueryParams :: Parser QueryParams
pQueryParams = try $ do
    key <- some alphaNumChar <?> "key"
    void $ char '='
    val <- some alphaNumChar <?> "value"
    void . optional $ char '&'
    pure (key, val)

pUri :: Parser Uri
pUri =
    do
        uriScheme <- pScheme <?> "scheme"
        void (char ':')
        uriAuthority <- optional pAuthority
        void . optional $ char '/'
        uriPath <- pPath
        uriQueryParams <- optional . try $ do
            void $ char '?'
            some pQueryParams
        uriFragment <- optional $ do
            void $ char '#'
            some alphaNumChar <?> "fragment"
        pure Uri{..}
        <* eof
