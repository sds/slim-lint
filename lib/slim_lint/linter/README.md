# Linters

Below is a list of linters supported by `slim-lint`, ordered alphabetically.

- [CommentControlStatement](#commentcontrolstatement)
- [ConsecutiveControlStatements](#consecutivecontrolstatements)
- [ControlStatementSpacing](#controlstatementspacing)
- [EmbeddedEngines](#embeddedengines)
- [EmptyControlStatement](#emptycontrolstatement)
- [EmptyLines](#emptylines)
- [FileLength](#filelength)
- [IndentationWidth](#indentationwidth)
- [InstanceVariables](#instancevariables)
- [LineLength](#linelength)
- [QuoteConsistency](#quoteconsistency)
- [RedundantDiv](#redundantdiv)
- [RuboCop](#rubocop)
- [StrictLocalsMissing](#strictlocalsmissing)
- [Syntax](#syntax)
- [Tab](#tab)
- [Tag](#tag)
- [TagAttribute](#tagattribute)
- [TagCase](#tagcase)
- [TrailingBlankLines](#trailingblanklines)
- [TrailingWhitespace](#trailingwhitespace)
- [Zwsp](#zwsp)

## CommentControlStatement

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports control statements with only comments.

**Bad**

```slim
-# This is a control statement comment
```

**Good**

```slim
/ This is a Slim comment
```

Slim comments should be preferred as they do not result in any generated Ruby
code and are optimized out of the parse tree during compilation.

## ConsecutiveControlStatements

| Option            | Description                                                   |
| ----------------- | ------------------------------------------------------------- |
| `max_consecutive` | Maximum number of control statements that can appear in a row |

Reports the appearance of multiple consecutive control statements.

**Bad**

```slim
- some_code
- some_more_code
- do_you_really_need_this_much_code?
```

**Better**

```slim
ruby:
  some_code
  some_more_code
  do_you_really_need_this_much_code?
```

**Best**

```slim
- helper_that_does_all_of_the_above
```

Large blocks of code in templates make them difficult to read and are usually
a smell. It is best to extract these into separate helpers whenever possible.

## ControlStatementSpacing

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports missing or superfluous spacing before and after control statements

**Bad**

```slim
div= some_code
```

**Good**

```slim
div = some_code
```

## EmbeddedEngines

Reports forbidden [embedded engines](https://github.com/slim-template/slim#embedded-engines-markdown-) if listed.

| Option              | Description                                      |
| ------------------- | ------------------------------------------------ |
| `forbidden_engines` | List of forbidden embedded engines. (default []) |

```yaml
linters:
  EmbeddedEngines:
    enabled: true
    forbidden_engines:
      - javascript
```

**Bad for above configuration**

```slim
p Something

javascript:
  alert('foo')
```

## EmptyControlStatement

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports control statements with no code.

**Bad**

```slim
p Something
-
p Something else
```

**Good**

```slim
p Something
p Something else
```

## EmptyLines

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports two or more consecutive blank lines.

**Bad**

```slim
p Something


p Something else
```

**Good**

```slim
p Something

p Something else
```

## FileLength

| Option | Description                                                     |
| ------ | --------------------------------------------------------------- |
| `max`  | Maximum number of lines a single file can have. (default `300`) |

You can configure this amount via the `max`
option on the linter, e.g. by adding the following to your `.slim-lint.yml`:

```yaml
linters:
  FileLength:
    max: 100
```

Long files are harder to read and usually indicative of complexity.

## IndentationWidth

Checks the number of spaces between a Slim line and its parent. This linter
is disabled by default. Set `width` to a positive integer (default `2`).

```yaml
linters:
  IndentationWidth:
    enabled: true
    width: 2
```

**Bad**

```slim
ul
    li One
```

**Good**

```slim
ul
  li One
```

The check ignores blank lines, comments, continuation lines and the contents
of text blocks and embedded engines. Use [Tab](#tab) to check for tabs.

## InstanceVariables

Reports instance variables in Slim templates. Use the `include` configuration
option to narrow down the files to e.g. only partial view templates in Rails:

```yaml
linters:
  InstanceVariables:
    enabled: true
    include:
      - app/views/**/_*.html.slim
```

**Bad for the above configuration**

In `app/views/somewhere/_partial.html.slim`:

```slim
= @hello
```

**Good for the above configuration**

In `app/views/somewhere/show.html.slim`:

```slim
= render 'partial', hello: @hello
```

In `app/views/somewhere/_partial.html.slim`:

```slim
= hello
```

The linter allows ensuring only local variables and/or helper methods are used
in the configured set of Slim templates. This is often encouraged in Rails
partial templates.

## LineLength

| Option | Description                                                      |
| ------ | ---------------------------------------------------------------- |
| `max`  | Maximum number of columns a single line can have. (default `80`) |

Wrap lines at 80 characters. You can configure this amount via the `max`
option on the linter, e.g. by adding the following to your `.slim-lint.yml`:

```yaml
linters:
  LineLength:
    max: 100
```

Long lines are harder to read and usually indicative of complexity.

## QuoteConsistency

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports inconsistent quote usage.

| Option           | Description                                 |
| ---------------- | ------------------------------------------- |
| `enforced_style` | Style to enforce. (default `single_quotes`) |

### Enforced Style

The `enforced_style` option can be set to `single_quotes` or `double_quotes`.

#### Single Quotes

**Bad**

```slim
p style="{ color: red; }" Something
```

**Good**

```slim
p style='color: red;' Something
```

#### Double Quotes

**Bad**

```slim
p style="{ color: red; }" Something
```

**Good**

```slim
p style='color: red;' Something
```

### Nested Quotes

Nested quotes are exempt from this linter.

The following is valid:

```slim
a href='javascript:void(0)' onclick="$('#create-modal').modal('show')"
```

## RedundantDiv

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports explicit uses of `div` when it would otherwise be implicit.

**Bad: `div` is unnecessary when class/ID is specified**

```slim
div.button
```

**Good: `div` is required when no class/ID is specified**

```slim
div
```

**Good**

```slim
.button
```

Slim was designed to be concise, and not embracing this makes the tool less
useful.

## RuboCop

| Option         | Description                      |
| -------------- | -------------------------------- |
| `ignored_cops` | Array of RuboCop cops to ignore. |

This linter integrates with [RuboCop](https://github.com/bbatsov/rubocop) (a
static code analyzer and style enforcer) to check the actual Ruby code in your
templates. It will respect any RuboCop-specific configuration you have set in
`.rubocop.yml` files, but will explicitly ignore some checks (like
`Style/IndentationWidth`) since the extracted Ruby code sent to RuboCop is not
well-formatted.

```slim
- name = 'James Brown'
- unused_variable = 42

p Hello #{name}!
```

**Output from `slim-lint`**

```
example.slim:2 [W] Useless assignment to variable - unused_variable
```

You can customize which RuboCop warnings you want to ignore by modifying
the `ignored_cops` option (see [`config/default.yml`](/config/default.yml)
for the full list of ignored cops). Note that if you modify the list you'll
need to re-include all the items from the default configuration.

You can also explicitly set which RuboCop configuration to use via the
`SLIM_LINT_RUBOCOP_CONF` environment variable. This is intended to be used
by external tools which run the linter on files in temporary directories
separate from the directory where the Slim template originally resided (and
thus where the normal `.rubocop.yml` would be picked up).

### Displaying Cop Names

You can display the name of the cop by adding the following to your
`.rubocop.yml` configuration:

```yaml
AllCops:
  DisplayCopNames: true
```

## StrictLocalsMissing

Reports on missing [strict locals magic comment](https://guides.rubyonrails.org/action_view_overview.html#strict-locals)
in Slim templates. Use the `include` configuration option to narrow down
the files to e.g. only partial view templates in Rails:

```yaml
linters:
  StrictLocalsMissing:
    enabled: true
    include:
      - app/views/**/_*.html.slim
```

**Bad for the above configuration**

In `app/views/somewhere/_partial.html.slim`:

```slim
= some_helper(foo, bar)
```

**Good for the above configuration**

In `app/views/somewhere/_partial.html.slim`:

```slim
/# locals: (foo:, bar: 'default')
= some_helper(foo, bar)
```

By default, Rails partial templates accept any local variables.
Strict locals, on the other hand, help define an explicit interface
for the template that shows which local variables it accepts.

## Syntax

Enabled by default. Compiles the template with Slim and checks the generated
Ruby for syntax errors without executing it. This catches errors that are not
visible to Slim's initial parser or to RuboCop's extracted Ruby, such as a Ruby
comment at the end of an output statement.

**Bad**

```slim
= 1 + 1 # this equals 2
```

**Good**

```slim
/ This equals 2
= 1 + 1
```

Compilation and syntax errors are reported with error severity. The check uses
the parser for the Ruby version running slim-lint, independently of the RuboCop
linter and its `TargetRubyVersion` setting. It does not require view helpers or
application objects to be available.

To disable the check:

```yaml
linters:
  Syntax:
    enabled: false
```

## Tab

Reports detection of tabs used for indentation.

## Tag

Reports forbidden tag if listed.

| Option           | Description                          |
| ---------------- | ------------------------------------ |
| `forbidden_tags` | List of forbidden tags. (default []) |

```yaml
linters:
  Tag:
    enabled: true
    forbidden_tags:
      - p
```

**Bad for above configuration**

```slim
p Something
P Something else
```

## TagAttribute

Reports forbidden tag attribute if listed.

| Option                 | Description                                    |
| ---------------------- | ---------------------------------------------- |
| `forbidden_attributes` | List of forbidden tag attributes. (default []) |

```yaml
linters:
  TagAttribute:
    enabled: true
    forbidden_attributes:
      - style
```

**Bad for above configuration**

```slim
p style="{ color: red; }" Something
P STYLE="{ color: blue; }" Something else
```

## TagCase

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports tag names with uppercase characters. Documents with an XML doctype
(`doctype xml`) are skipped, since XML tag names are case-sensitive (e.g.
`pubDate` in an RSS feed).

**Bad**

```slim
BODY
  P My paragraph
```

**Good**

```slim
body
  p My paragraph
```

While the HTML standard does not require lowercase tag names, they are a
_de facto_ standard and are used in almost all documentation and specifications
available online. However, lowercase tags are required for XHTML documents, so
using them consistently results in more portable code.

## TrailingBlankLines

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports trailing blank lines.

## TrailingWhitespace

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports trailing whitespace (spaces or tabs) on any lines in a Slim document.

## Zwsp

_Supports autocorrect (`-a`/`--autocorrect`)._

Reports it contains ZWSP(zero width space).

**Bad**

```slim
| Hello Zwsp\u200b
```

**Good**

```slim
| Hello without zwsp
```
