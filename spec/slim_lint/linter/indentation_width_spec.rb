# frozen_string_literal: true

require 'spec_helper'

describe SlimLint::Linter::IndentationWidth do
  include_context 'linter'

  context 'with a four-space step' do
    let(:slim) { "section\n    p Hello\n" }

    it 'is disabled by default' do
      expect(config['enabled']).to be(false)
    end

    it 'warns about the step without suggesting a correction' do
      expect(subject).to report_lint line: 2, count: 1
      expect(subject.lints.first.severity).to eq(:warning)
      expect(subject.lints.first.message).to eq('Expected 2 spaces of indentation, found 4')
      expect(subject.lints.first).not_to be_correctable
    end
  end

  context 'with a byte order mark' do
    let(:slim) { "\uFEFFmain\n    p Hello\n" }

    it { should report_lint line: 2, count: 1 }
  end

  context 'with tabs and comments at other widths' do
    let(:slim) { "main\n\tp Tab\naside\n    / Comment\n    - # Ruby comment\n" }

    it { should_not report_lint }
  end

  context 'with siblings, nested children and a dedent' do
    let(:slim) { <<~SLIM }
      main
          section
            p First
          section
            p Second

      footer
        small Valid
    SLIM

    it 'checks each child against its actual parent' do
      expect(subject.lints.map(&:line)).to eq([2, 4])
    end
  end

  context 'with a custom width' do
    let(:config) { super().merge('width' => 3) }
    let(:slim) { "main\n   article\n      p Hello\nfooter\n  p Short\n" }

    it { should report_lint line: 5, count: 1 }

    it 'rejects invalid widths' do
      document = SlimLint::Document.new(slim, config: config)
      [0, -1, '2'].each do |width|
        expect { described_class.new('width' => width).run(document) }
          .to raise_error(SlimLint::Exceptions::ConfigurationError, /positive integer/)
      end
    end
  end

  context 'with multiline attributes and a Ruby continuation' do
    let(:slim) { <<~'SLIM' }
      main
        a[
             href='/'
           ] Home
        div class="a \
             b"
          = helper( \
                  value)
      footer
          p Too far
    SLIM

    it { should report_lint line: 10, count: 1 }
  end

  context 'with embedded code, comments and multiline text' do
    let(:slim) { <<~SLIM }
      main
        javascript:
             alert('hello');
        / A comment
              p Ignored
        | First line
             next line
        p Back in Slim
    SLIM

    it { should_not report_lint }
  end

  context 'with inline configuration' do
    let(:slim) { <<~SLIM }
      / slim-lint:disable IndentationWidth
      main
          p Hidden
      / slim-lint:enable IndentationWidth
      footer
          p Visible
    SLIM

    it { should report_lint line: 6, count: 1 }
  end
end
