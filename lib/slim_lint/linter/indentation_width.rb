# frozen_string_literal: true

module SlimLint
  # Checks the increase in indentation from each parent to its children.
  class Linter::IndentationWidth < Linter
    include LinterRegistry

    # Slim consumes continuations and block contents while parsing their opening
    # line. The resulting S-expression can lose those line breaks (see #201).
    class IndentationParser < ::Slim::Parser
      def each_indent(source, &block)
        @on_indent = block
        call(::Temple::Filters::RemoveBOM.new.call(source))
      end

      protected

      def parse_line
        number = @lineno
        super
        return if @indents.size < 2

        @on_indent.call(number, @indents.last - @indents[-2])
      end
    end
    private_constant :IndentationParser

    on_start do |_sexp|
      width = config['width']
      unless width.is_a?(Integer) && width.positive?
        raise Exceptions::ConfigurationError, 'IndentationWidth requires a positive integer width'
      end

      node = Struct.new(:line)
      unit = width == 1 ? 'space' : 'spaces'
      IndentationParser.new.each_indent(document.source) do |number, actual|
        next if actual == width

        line = document.source_lines[number - 1]
        next if line.strip.empty? || line.match?(%r{\A *(?:\t|/|-\s*#)})

        report_lint(node.new(number), "Expected #{width} #{unit} of indentation, found #{actual}")
      end
      :stop
    end
  end
end
