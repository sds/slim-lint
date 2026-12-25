# frozen_string_literal: true

module SlimLint
  # Checks for consistent quote usage in HTML attributes
  class Linter::QuoteConsistency < Linter
    include LinterRegistry
    support_autocorrect

    MSG = 'Inconsistent quote style. %s'

    # The text before a quoted attribute value, e.g. `a title=`
    ATTRIBUTE_NAME = /\S[\s\[({]+[^\s"'<>=]+=\z/

    on [:html, :attrs] do |node|
      line = document.source_lines[node.line - 1]

      # Skip lines without any quotes
      next unless line =~ /['"]/

      # Find all quoted strings in attributes (ignoring nested quotes)
      single_quotes = line.scan(/^(?:[^'"]*'[^'"]*'[^'"]*)?(?:[^'"]*)('[^'"]*')/)
      double_quotes = line.scan(/^(?:[^'"]*'[^'"]*'[^'"]*)?(?:[^'"]*)("[^'"]*")/)

      if enforced_style == :single_quotes && double_quotes.any?
        report_lint(node,
                    format(MSG, "Use single quotes for attribute values (')"),
                    correction: correction_for(line, '"', "'"))
      elsif enforced_style == :double_quotes && single_quotes.any?
        report_lint(node,
                    format(MSG, 'Use double quotes for attribute values (")'),
                    correction: correction_for(line, "'", '"'))
      end
    end

    private

    def correction_for(line, from, to)
      return if correct_quotes(line, from, to) == line

      ->(source_line) { correct_quotes(source_line, from, to) }
    end

    def correct_quotes(source_line, from, to)
      return source_line if complex_interpolation?(source_line)

      source_line.gsub(/\\.|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/) do |string|
        next string unless string.start_with?(from)
        next string unless swappable?(string[1..-2], to, Regexp.last_match.pre_match)

        "#{to}#{string[1..-2]}#{to}"
      end
    end

    # Quotes or braces inside an interpolation make it unclear where a string ends
    def complex_interpolation?(source_line)
      source_line.gsub(/\#\{[^{}'"]*\}/, '').include?('#{')
    end

    # Slim treats both quotes the same, but in Ruby code escapes and
    # interpolation depend on them
    def swappable?(content, quote, before)
      return false if content.include?(quote) || content.include?('\\')

      !content.include?('#{') || before.match?(ATTRIBUTE_NAME)
    end

    def enforced_style
      config['enforced_style']&.to_sym || :single_quotes
    end
  end
end
