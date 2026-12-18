#!/usr/bin/env nu

const ARTICLE_DIR = "articles"
const INDEX_FILE = "index.html"

def main [] {
    let title = (input "Enter Article title: ")
    let date_str = (date now | format date "%Y-%m-%d")

    mkdir $ARTICLE_DIR

    let numbers = (
        ls $ARTICLE_DIR
        | get name
        | path basename
        | each { |f| $f | parse -r '^(?<num>\d+)\.html$' }
        | flatten
        | get num
        | into int
    )
    let next_num = if ($numbers | is-empty) { 1 } else { ($numbers | math max) + 1 }
    let new_filename = $"($next_num).html"
    let new_filepath = ($ARTICLE_DIR | path join $new_filename)

    let html_template = $"
<!doctype html>
<html>
    <head>
        <meta charset=\"UTF-8\" />
        <link rel=\"stylesheet\" href=\"../style.css\" />
        <link rel=\"icon\" href=\"/public/minerva-juppiter.svg\" />
        <title>($title)</title>
    </head>
    <body>
        <header>
            <h1>Blog</h1>
            <h2>by Minerva_Juppiter</h2>
            <nav>
                <a href=\"/\">Home</a>
                /
                <a href=\"/about\">About</a>
            </nav>
        </header>
        <article>
            <h1>($title)</h1>
            <h3>($date_str)</h3>
        </article>
        <footer>
            <p>@all right reserved by Minerva_Juppiter</p>
        </footer>
    </body>
</html>"

    $html_template | save -f $new_filepath

    if ($INDEX_FILE | path exists) {
        let new_li = $"                    <li>\n                        <a href=\"($ARTICLE_DIR)/($new_filename)\">($title)</a>\n                    </li>"

        let updated = (
            open --raw $INDEX_FILE
            | lines
            | each { |line|
                if ($line | str contains "<ul>") {
                    [$line, $new_li]
                } else {
                    [$line]
                }
            }
            | flatten
            | str join "\n"
        )

        $"($updated)\n" | save -f $INDEX_FILE
    }

    print $"Generated: ($new_filepath)"
    print $"Updated: ($INDEX_FILE) \(Inserted '($title)' at the top of the list\)"
}
