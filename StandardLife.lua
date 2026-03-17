-- Standard Life Deutschland Banking Extension für MoneyMoney
-- Autor: Georg J. Lutz (github.com/iSchorsch)
-- Lizenz: MIT

WebBanking {
  version     = 1.00,
  url         = "https://my.standardlife.de",
  services    = {"Standard Life DE"},
  description = "Standard Life Deutschland – Vertragsstand in MoneyMoney anzeigen",
}

function SupportsBank(protocol, bankCode)
  return protocol == ProtocolWebBanking and bankCode == "Standard Life DE"
end

local con = nil

local loginUrl  = "https://my.standardlife.de/slcontroller/login/page.login.xhtml"
local homeUrl   = "https://my.standardlife.de/slcontroller/home/page.home.xhtml"
local logoutUrl = "https://my.standardlife.de/slcontroller/login/page.logout.xhtml"

local function trim(s)
  if not s then return "" end
  return s:match("^%s*(.-)%s*$")
end

local function decodeEntities(s)
  if not s then return "" end
  return s:gsub("&amp;",  "&")
          :gsub("&lt;",   "<")
          :gsub("&gt;",   ">")
          :gsub("&quot;", '"')
          :gsub("&#39;",  "'")
          :gsub("&nbsp;", " ")
end

local function parseAmount(s)
  if not s then return nil end
  s = trim(s):gsub("%.", ""):gsub(",", ".")
  return tonumber(s)
end

local function urlencode(s)
  s = tostring(s or "")
  return s:gsub("([^%w%-%.%_%~ ])", function(c)
    return string.format("%%%02X", string.byte(c))
  end):gsub(" ", "+")
end

-- ---------------------------------------------------------------
-- LoginPage
-- ---------------------------------------------------------------
function LoginPage()
  return {
    title  = "Standard Life Login",
    fields = {
      { label = "Benutzername", id = "username", type = "text"     },
      { label = "Passwort",     id = "password", type = "password" },
    }
  }
end

-- ---------------------------------------------------------------
-- InitializeSession
-- ---------------------------------------------------------------
function InitializeSession(protocol, bankCode, username, reserved, password)
  con = Connection()
  con.language  = "de-de"
  con.userAgent = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.3 Safari/605.1.15"

  -- Login-Seite laden (setzt Session-Cookie)
  local html = con:request("GET", loginUrl, "", "", {})
  if not html then
    return "Login-Seite konnte nicht geladen werden."
  end

  -- ViewState aus slContentForm holen (letzter im HTML)
  local viewState = nil
  for vs in html:gmatch('name="javax%.faces%.ViewState"[^>]-value="([^"]+)"') do
    viewState = vs
  end
  if not viewState then
    return "ViewState nicht gefunden."
  end

  local crsfToken = html:match('name="crsftoken"[^>]-value="([^"]+)"') or ""

  -- POST-Body in Browser-Reihenfolge
  local parts = {
    urlencode("slContentForm") .. "=" .. urlencode("slContentForm"),
    urlencode("crsftoken") .. "=" .. urlencode(crsfToken),
    urlencode("slContentForm:slUsername") .. "=" .. urlencode(username),
    urlencode("slContentForm:slPassword") .. "=" .. urlencode(password),
    urlencode("slContentForm:swidth") .. "=" .. urlencode("1280"),
    urlencode("slContentForm:sheight") .. "=" .. urlencode("800"),
    urlencode("slContentForm:targetPage") .. "=" .. urlencode(""),
    urlencode("slContentForm:login:hiddenSubmitButton") .. "=" .. urlencode("ui-button"),
    urlencode("slContentForm:login:login") .. "=" .. urlencode("slContentForm:login:login"),
    urlencode("javax.faces.ViewState") .. "=" .. urlencode(viewState),
  }
  local postBody = table.concat(parts, "&")

  -- Login POST
  con:request("POST", loginUrl, postBody, "application/x-www-form-urlencoded", {
    ["Referer"]      = loginUrl,
    ["Origin"]       = "https://my.standardlife.de",
    ["Content-Type"] = "application/x-www-form-urlencoded",
  })

  -- Home laden und Login-Erfolg prüfen
  local homeHtml = con:request("GET", homeUrl, "", "", {
    ["Referer"] = loginUrl,
  })

  if homeHtml and (homeHtml:find("tblContractsCustomer") or homeHtml:find("Herzlich willkommen")) then
    return nil  -- Erfolg!
  end

  if homeHtml and homeHtml:find("Benutzername oder Passwort") then
    return "Benutzername oder Passwort falsch."
  end

  return "Login fehlgeschlagen."
end

-- ---------------------------------------------------------------
-- ListAccounts
-- ---------------------------------------------------------------
function ListAccounts(knownAccounts)
  local html = con:request("GET", homeUrl, "", "", {})

  if not html or not html:find("tblContractsCustomer") then
    return { {
      name          = "Standard Life Vertrag",
      accountNumber = "0",
      currency      = "EUR",
      type          = AccountTypeOther,
    } }
  end

  local accounts = {}

  for number, product in html:gmatch('>%s*(%d%d%d%d%d%d%d+)%s*</a>.-<td[^>]*>([^<]+)</td>') do
    number  = trim(number)
    product = trim(decodeEntities(product))
    if number ~= "" then
      table.insert(accounts, {
        name          = product ~= "" and product or "Standard Life Vertrag",
        accountNumber = number,
        currency      = "EUR",
        type          = AccountTypeOther,
      })
    end
  end

  if #accounts == 0 then
    local number = html:match('>%s*(%d%d%d%d%d%d%d+)%s*</')
    table.insert(accounts, {
      name          = "Standard Life Vertrag",
      accountNumber = trim(number or "0"),
      currency      = "EUR",
      type          = AccountTypeOther,
    })
  end

  return accounts
end

-- ---------------------------------------------------------------
-- RefreshAccount
-- ---------------------------------------------------------------
function RefreshAccount(account, since)
  local html = con:request("GET", homeUrl, "", "", {})
  if not html then
    return nil, "Home-Seite konnte nicht geladen werden."
  end

  -- "zum 06.03.2026: 53.205,60 €"
  local balanceStr = html:match(': ([%d%.]+,%d%d) %€')
                  or html:match('([%d%.]+,%d%d) %€')

  return {
    balance      = parseAmount(balanceStr) or 0,
    transactions = {},
  }
end

-- ---------------------------------------------------------------
-- EndSession
-- ---------------------------------------------------------------
function EndSession()
  if con then
    con:request("GET", logoutUrl, "", "", {})
  end
end
