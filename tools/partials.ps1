<#
  Injecte les blocs communs (ressources <head>, en-tete, pied de page) dans
  toutes les pages HTML du site, entre des marqueurs :

    <!-- @assets --> ... <!-- /@assets -->
    <!-- @header:CLE --> ... <!-- /@header -->     (CLE = home|about|experience|projects|articles|none)
    <!-- @footer --> ... <!-- /@footer -->

  Le site existe en deux langues, une par dossier :
    pages/  -> francais (langue par defaut)
    en/     -> anglais
  La langue d'une page est deduite de son dossier. Le selecteur FR / EN
  pointe vers la meme page dans l'autre langue (ou vers l'accueil de la
  rubrique si elle n'est pas traduite) et les balises hreflang sont ajoutees.

  Modifier le menu ou le pied de page ICI, puis lancer depuis la racine du depot :
    powershell -ExecutionPolicy Bypass -File tools/partials.ps1

  Ce fichier est enregistre en UTF-8 avec BOM (lecture correcte par
  Windows PowerShell 5.1 si des caracteres non ASCII y sont ajoutes).
#>

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$utf8 = New-Object System.Text.UTF8Encoding $false
$site = 'https://elouali-code.github.io/elouali.github.io'

# Dossier de chaque langue, dans l'ordre du selecteur
$langs = [ordered]@{ fr = 'pages'; en = 'en' }
$langLabel = @{ fr = 'FR'; en = 'EN' }
$langName  = @{ fr = 'Fran&ccedil;ais'; en = 'English' }

$T = @{
  fr = @{
    skip = 'Aller au contenu'; brandHome = 'Accueil &mdash; Abderrahman El Ouali'; role = 'Data Engineer &middot; Architecture IT'
    navAria = 'Navigation principale'; cta = 'Me contacter'; theme = 'Basculer le th&egrave;me clair / sombre'; menu = 'Ouvrir le menu'
    langAria = 'Choisir la langue'
    home = 'Accueil'; about = '&Agrave; propos'; experience = 'Parcours'; projects = 'Projets'; articles = 'Articles'
    tagline = 'Ing&eacute;nieur INSA Toulouse &mdash; data engineering, architecture IT et cloud.'
    fNav = 'Navigation'; fProjects = 'Projets'; fRes = 'Ressources'; contact = 'Contact'
    catData = 'Data &amp; IA'; catArchi = 'Architecture IT'; catDev = 'DevOps &amp; Dev'
    cv = 'CV (PDF)'; rights = 'Tous droits r&eacute;serv&eacute;s.'; top = 'Haut de page'
  }
  en = @{
    skip = 'Skip to content'; brandHome = 'Home &mdash; Abderrahman El Ouali'; role = 'Data Engineer &middot; IT Architecture'
    navAria = 'Main navigation'; cta = 'Contact me'; theme = 'Toggle light / dark theme'; menu = 'Open menu'
    langAria = 'Choose language'
    home = 'Home'; about = 'About'; experience = 'Experience'; projects = 'Projects'; articles = 'Articles'
    tagline = 'INSA Toulouse engineer &mdash; data engineering, IT architecture and cloud.'
    fNav = 'Navigation'; fProjects = 'Projects'; fRes = 'Resources'; contact = 'Contact'
    catData = 'Data &amp; AI'; catArchi = 'IT Architecture'; catDev = 'DevOps &amp; Dev'
    cv = 'Resume (PDF, French)'; rights = 'All rights reserved.'; top = 'Back to top'
  }
}

$navItems = @(
  @{ key = 'home';       href = 'index.html' },
  @{ key = 'about';      href = 'about.html' },
  @{ key = 'experience'; href = 'experiences.html' },
  @{ key = 'projects';   href = 'projects-hub.html' },
  @{ key = 'articles';   href = 'articles.html' }
)

# Chemin (depuis la racine du depot) de la meme page dans une autre langue, ou repli.
function Get-Counterpart([string]$lang, [string]$relInLang) {
  $folder = $langs[$lang]
  if (Test-Path (Join-Path $repo "$folder/$relInLang")) { return "$folder/$relInLang" }
  if ($relInLang -like 'projects/*') { return "$folder/projects-hub.html" }
  return "$folder/index.html"
}

function Get-Assets([string]$a, [string]$lang, [string]$relInLang) {
  $fonts = 'family=Inter:wght@400;500;600;700'
  $alt = @()
  if ($relInLang) {
    foreach ($l in $langs.Keys) {
      $folder = $langs[$l]
      if (Test-Path (Join-Path $repo "$folder/$relInLang")) {
        $alt += "  <link rel=""alternate"" hreflang=""$l"" href=""$site/$folder/$relInLang"" />"
      }
    }
    if ($alt.Count -gt 1 -and (Test-Path (Join-Path $repo "pages/$relInLang"))) {
      $alt += "  <link rel=""alternate"" hreflang=""x-default"" href=""$site/pages/$relInLang"" />"
    } elseif ($alt.Count -le 1) { $alt = @() }
  }
  $altBlock = if ($alt.Count) { "`n" + ($alt -join "`n") } else { '' }
@"
<!-- @assets -->
  <meta name="theme-color" content="#0a0e1a" />
  <link rel="icon" type="image/png" href="${a}favicon.png" />
  <link rel="apple-touch-icon" href="${a}favicon.png" />$altBlock
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?$fonts&amp;display=swap" />
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" />
  <link rel="stylesheet" href="${a}assets/css/site.css" />
  <script>try{var t=localStorage.getItem('portfolio-theme');if(t)document.documentElement.setAttribute('data-theme',t);}catch(e){}</script>
  <script src="${a}assets/js/site.js" defer></script>
  <!-- /@assets -->
"@
}

function Get-LangSwitch([string]$a, [string]$lang, [string]$relInLang) {
  if (-not $relInLang) { return '' }
  $s = $T[$lang]
  $links = ($langs.Keys | ForEach-Object {
    $target = Get-Counterpart $_ $relInLang
    $cur = if ($_ -eq $lang) { ' aria-current="true"' } else { '' }
    "<a href=""$a$target"" hreflang=""$_"" lang=""$_"" title=""$($langName[$_])""$cur>$($langLabel[$_])</a>"
  }) -join ''
  return "`n        <div class=""lang-switch"" role=""group"" aria-label=""$($s.langAria)"">$links</div>"
}

function Get-Header([string]$a, [string]$p, [string]$active, [string]$lang, [string]$relInLang) {
  $s = $T[$lang]
  $links = ($navItems | ForEach-Object {
    $current = if ($_.key -eq $active) { ' aria-current="page"' } else { '' }
    "          <li><a href=""$p$($_.href)""$current>$($s[$_.key])</a></li>"
  }) -join "`n"
  $switch = Get-LangSwitch $a $lang $relInLang
@"
<!-- @header:$active -->
  <a class="skip-link" href="#main">$($s.skip)</a>
  <header class="site-header">
    <div class="container header-inner">
      <a class="brand" href="${p}index.html" aria-label="$($s.brandHome)">
        <img src="${a}assets/images/IMG_0318.webp" alt="" width="38" height="38" />
        <span class="brand-text"><strong>Abderrahman El Ouali</strong><small>$($s.role)</small></span>
      </a>
      <nav class="site-nav" id="site-nav" aria-label="$($s.navAria)">
        <ul>
$links
        </ul>
        <a class="btn btn-primary nav-cta-mobile" href="${p}index.html#contact">$($s.cta)</a>
      </nav>
      <div class="header-actions">$switch
        <button class="icon-btn theme-toggle" id="theme-toggle" type="button" aria-label="$($s.theme)"><i class="fas fa-moon"></i><i class="fas fa-sun"></i></button>
        <a class="btn btn-primary btn-sm nav-cta" href="${p}index.html#contact">$($s.cta)</a>
        <button class="icon-btn nav-toggle" id="nav-toggle" type="button" aria-expanded="false" aria-controls="site-nav" aria-label="$($s.menu)"><span></span><span></span><span></span></button>
      </div>
    </div>
  </header>
  <!-- /@header -->
"@
}

function Get-Footer([string]$a, [string]$p, [string]$lang) {
  $s = $T[$lang]
@"
<!-- @footer -->
  <footer class="site-footer">
    <div class="container footer-grid">
      <div class="footer-brand">
        <strong>Abderrahman El Ouali</strong>
        <p>$($s.tagline)</p>
        <div class="socials">
          <a href="https://www.linkedin.com/in/elouali/" target="_blank" rel="noopener noreferrer" aria-label="LinkedIn"><i class="fab fa-linkedin-in"></i></a>
          <a href="https://github.com/elouali-code" target="_blank" rel="noopener noreferrer" aria-label="GitHub"><i class="fab fa-github"></i></a>
          <a href="mailto:el-ouali@insa-toulouse.fr" aria-label="Email"><i class="fas fa-envelope"></i></a>
        </div>
      </div>
      <div>
        <h4>$($s.fNav)</h4>
        <ul>
          <li><a href="${p}about.html">$($s.about)</a></li>
          <li><a href="${p}experiences.html">$($s.experience)</a></li>
          <li><a href="${p}articles.html">$($s.articles)</a></li>
          <li><a href="${p}index.html#contact">$($s.contact)</a></li>
        </ul>
      </div>
      <div>
        <h4>$($s.fProjects)</h4>
        <ul>
          <li><a href="${p}projects-data.html">$($s.catData)</a></li>
          <li><a href="${p}projects-archi.html">$($s.catArchi)</a></li>
          <li><a href="${p}projects-dev.html">$($s.catDev)</a></li>
        </ul>
      </div>
      <div>
        <h4>$($s.fRes)</h4>
        <ul>
          <li><a href="${a}assets/docs/Cv_EL_OUALI_2025.pdf" download><i class="fas fa-file-arrow-down"></i>$($s.cv)</a></li>
          <li><a href="https://www.linkedin.com/in/elouali/" target="_blank" rel="noopener noreferrer"><i class="fab fa-linkedin-in"></i>LinkedIn</a></li>
          <li><a href="https://github.com/elouali-code" target="_blank" rel="noopener noreferrer"><i class="fab fa-github"></i>GitHub</a></li>
        </ul>
      </div>
    </div>
    <div class="container footer-bottom">
      <span>&copy; <span data-year>2026</span> Abderrahman El Ouali. $($s.rights)</span>
      <a href="#top">$($s.top) <i class="fas fa-arrow-up"></i></a>
    </div>
  </footer>
  <script src="https://cdn.botpress.cloud/webchat/v3.5/inject.js" defer></script>
  <script src="https://files.bpcontent.cloud/2026/02/10/08/20260210084024-LPO917N1.js" defer></script>
  <!-- /@footer -->
"@
}

$files = @()
foreach ($folder in $langs.Values) {
  $dir = Join-Path $repo $folder
  if (Test-Path $dir) { $files += @(Get-ChildItem -Path $dir -Recurse -Filter *.html) }
}
$notFound = Join-Path $repo '404.html'
if (Test-Path $notFound) { $files += Get-Item $notFound }

$opts = [System.Text.RegularExpressions.RegexOptions]::Singleline
$count = 0

foreach ($f in $files) {
  $rel = $f.FullName.Substring($repo.Length + 1) -replace '\\', '/'
  if ($rel -eq '404.html') {
    # La 404 est servie depuis n'importe quelle URL : chemins absolus, en francais.
    # Le site est servi sous /elouali.github.io/ (site de projet GitHub Pages).
    $a = '/elouali.github.io/'; $p = '/elouali.github.io/pages/'; $lang = 'fr'; $relInLang = ''
  } else {
    $top = $rel.Split('/')[0]
    $lang = ($langs.Keys | Where-Object { $langs[$_] -eq $top } | Select-Object -First 1)
    $relInLang = $rel.Substring($top.Length + 1)
    $depth = ($rel.Split('/').Count) - 1          # pages/x.html => 1
    $a = '../' * $depth
    $p = '../' * ($depth - 1)
  }

  $html = [System.IO.File]::ReadAllText($f.FullName, $utf8)
  $orig = $html

  $html = [regex]::Replace($html, '<!-- @assets -->.*?<!-- /@assets -->', { param($m) Get-Assets $a $lang $relInLang }, $opts)
  $html = [regex]::Replace($html, '<!-- @header:(\w+) -->.*?<!-- /@header -->', { param($m) Get-Header $a $p $m.Groups[1].Value $lang $relInLang }, $opts)
  $html = [regex]::Replace($html, '<!-- @footer -->.*?<!-- /@footer -->', { param($m) Get-Footer $a $p $lang }, $opts)

  if ($html -ne $orig) {
    [System.IO.File]::WriteAllText($f.FullName, $html, $utf8)
    $count++
  }
}

Write-Host "Partials injectes dans $count fichier(s)."
