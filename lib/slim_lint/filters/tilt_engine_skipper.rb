# frozen_string_literal: true

module SlimLint::Filters
  # Keeps {Slim::Embedded} from rendering the embedded engines it runs through
  # Tilt at compile time (Markdown, Sass, CoffeeScript, etc.), leaving their text
  # as is. Linters don't need the rendered text, and rendering it requires gems
  # which may not be installed where slim-lint runs.
  class TiltEngineSkipper < Slim::Filter
    # Engines whose text can contain interpolated Ruby code.
    INTERPOLATED_ENGINES = %i[asciidoc creole markdown mediawiki org rdoc textile wiki].freeze

    # Engines whose text is passed as is to Tilt.
    STATIC_ENGINES = %i[coffee less opal sass scss styl].freeze

    # Handle embedded engine expression `[:slim, :embedded, name, body, attrs]`
    #
    # @param name [String]
    # @param body [Array]
    # @param attrs [Array] attributes of the engine, only since Slim 4
    # @return [Array]
    def on_slim_embedded(name, body, *attrs)
      case name.to_sym
      when *INTERPOLATED_ENGINES
        # These engines ignore their attributes
        tag(body)
      when *STATIC_ENGINES
        tag(static_text(body), *attrs)
      else
        [:slim, :embedded, name, body, *attrs]
      end
    end

    private

    # Stands for the HTML around the text once rendered, so a block with nothing
    # but interpolated code isn't mistaken for that code alone.
    def tag(body, attrs = [:html, :attrs])
      [:html, :tag, 'div', attrs, body]
    end

    # Line breaks are left to the `[:newline]`s, or they would count twice. The
    # text isn't Ruby code, even if Sass has its own `#{}`.
    def static_text(body)
      text = Slim::TextCollector.new.call(body).delete("\n")
      [:multi, [:static, text], Slim::NewlineCollector.new.call(body)]
    end
  end
end
