# frozen_string_literal: true

require 'spec_helper'

describe SlimLint::RubyExtractor do
  let(:extractor) { described_class.new }

  describe '#extract' do
    let(:sexp) { SlimLint::RubyExtractEngine.new.call(normalize_indent(slim)) }
    subject { extractor.extract(sexp) }

    context 'with an empty Slim document' do
      let(:slim) { '' }
      its(:source) { should == '' }
      its(:source_map) { should == {} }
    end

    context 'with verbatim text' do
      let(:slim) { <<-SLIM }
        | Hello world
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with verbatim text on multiple lines' do
      let(:slim) { <<-SLIM }
        |
          Hello
          world
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 2 } }
    end

    context 'with code after verbatim text on multiple lines' do
      let(:slim) { <<-SLIM }
        - if x
          |
            multi
            line
        = bar
      SLIM

      its(:source) { should == "if x\n_slim_lint_puts_0\nend\nbar" }
      its(:source_map) { should == { 1 => 1, 2 => 3, 3 => 5, 4 => 5 } }
    end

    context 'with code after verbatim text with blank lines and interpolation' do
      let(:slim) { <<-SLIM }
        - if x
          | a


            b \#{y}
        = bar
      SLIM

      its(:source) { should == "if x\n_slim_lint_puts_0\ny\nend\nbar" }
      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 5, 4 => 6, 5 => 6 } }
    end

    context 'with verbatim text with trailing whitespace' do
      let(:slim) { <<-SLIM }
        ' Hello world
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with inline static HTML' do
      let(:slim) { <<-SLIM }
        <p><b>Hello world!</b></p>
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with control code' do
      let(:slim) { <<-SLIM }
        - some_expression
      SLIM

      its(:source) { should == 'some_expression' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with output code' do
      let(:slim) { <<-SLIM }
        = some_expression
      SLIM

      its(:source) { should == 'some_expression' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with output code with block contents' do
      let(:slim) { <<-SLIM }
        = simple_form_for User.new, url: some_url do |f|
          = f.input :email, autofocus: true
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        simple_form_for User.new, url: some_url do |f|
        f.input :email, autofocus: true
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3 } }
    end

    context 'with output code with block contents containing Ruby attributes' do
      let(:slim) { <<-SLIM }
        = link_to root_path do
          - url = some_url
          a href=url
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        link_to root_path do
        url = some_url
        _slim_lint_puts_0
        url
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 3, 5 => 4 } }
    end

    context 'with output code with nested blocks containing Ruby attributes' do
      let(:slim) { <<-SLIM }
        = capture
          - items.each do |item|
            div id=item.id
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        capture do
        items.each do |item|
        _slim_lint_puts_0
        item.id
        end
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 3, 5 => 4, 6 => 4 } }
    end

    context 'with output without escaping' do
      let(:slim) { <<-SLIM }
        == some_expression
      SLIM

      its(:source) { should == 'some_expression' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with a code comment' do
      let(:slim) { <<-SLIM }
        / This line will not appear
      SLIM

      its(:source) { should == '' }
      its(:source_map) { should == {} }
    end

    context 'with an HTML comment' do
      let(:slim) { <<-SLIM }
        /! This line will appear
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with an Internet Explorer conditional comment' do
      let(:slim) { <<-SLIM }
        /[if IE]
          Get a better browser
      SLIM

      its(:source) { should == "_slim_lint_puts_0\n_slim_lint_puts_1" }
      its(:source_map) { should == { 1 => 2, 2 => 2 } }
    end

    context 'with doctype tag' do
      let(:slim) { <<-SLIM }
        doctype xml
      SLIM

      its(:source) { should == '_slim_lint_puts_0' }
      its(:source_map) { should == { 1 => 1 } }
    end

    context 'with an HTML tag' do
      let(:slim) { <<-SLIM }
        p A paragraph
      SLIM

      its(:source) { should == "_slim_lint_puts_0\n_slim_lint_puts_1" }
      its(:source_map) { should == { 1 => 1, 2 => 1 } }
    end

    context 'with an HTML tag with interpolation' do
      let(:slim) { <<-SLIM }
        p A \#{adjective} paragraph for \#{noun}
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
      _slim_lint_puts_0
      _slim_lint_puts_1
      adjective
      _slim_lint_puts_2
      noun
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 1, 3 => 1, 4 => 1, 5 => 1 } }
    end

    context 'with an HTML tag with static attributes' do
      let(:slim) { <<-SLIM }
        p class="highlight"
      SLIM

      its(:source) { should == "_slim_lint_puts_0\n_slim_lint_puts_1" }
      its(:source_map) { should == { 1 => 1, 2 => 1 } }
    end

    context 'with an HTML tag with Ruby attributes' do
      let(:slim) { <<-SLIM }
        p class=user.class id=user.id
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        _slim_lint_puts_0
        user.class
        user.id
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 1, 3 => 1 } }
    end

    context 'with a dynamic tag splat' do
      let(:slim) { <<-SLIM }
        *some_dynamic_tag Hello World!
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        _slim_lint_puts_0
        some_dynamic_tag
        _slim_lint_puts_1
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 1, 3 => 1 } }
    end

    context 'with an if statement' do
      let(:slim) { <<-SLIM }
        - if condition_true?
          | It's true!
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        if condition_true?
        _slim_lint_puts_0
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3 } }
    end

    context 'with an if/else statement' do
      let(:slim) { <<-SLIM }
        - if condition_true?
          | It's true!
        - else
          | It's false!
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        if condition_true?
        _slim_lint_puts_0
        else
        _slim_lint_puts_1
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5 } }
    end

    context 'with an if/elsif/else statement' do
      let(:slim) { <<-SLIM }
        - if condition_true?
          | It's true!
        - elsif something_else?
          | ???
        - else
          | It's false!
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        if condition_true?
        _slim_lint_puts_0
        elsif something_else?
        _slim_lint_puts_1
        else
        _slim_lint_puts_2
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 6, 7 => 7 } }
    end

    context 'with an if/else statement with statements following it' do
      let(:slim) { <<-SLIM }
        - if condition_true?
          | It's true!
        - else
          | It's false!
        - following_statement
        - another_statement
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        if condition_true?
        _slim_lint_puts_0
        else
        _slim_lint_puts_1
        end
        following_statement
        another_statement
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5, 6 => 5, 7 => 6 } }
    end

    context 'with an output statement with statements following it' do
      let(:slim) { <<-SLIM }
        = some_output
        - some_statement
        - another_statement
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        some_output
        some_statement
        another_statement
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3 } }
    end

    context 'with an output statement that spans multiple lines' do
      let(:slim) { <<-SLIM }
        = some_output 1,
                      2,
                      3
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
      some_output 1,
      2,
      3
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3 } }
    end

    context 'with a control statement that spans multiple lines' do
      let(:slim) { <<-SLIM }
        - some_method 1,
                      2,
                      3
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
      some_method 1,
      2,
      3
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3 } }
    end

    context 'with an embedded engine rendered by Tilt' do
      let(:slim) { <<-SLIM }
        - if foo
          scss:
            p { color: $red; }
            a { color: $blue; }
        = bar
      SLIM

      its(:source) { should == "if foo\n_slim_lint_puts_0\n_slim_lint_puts_1\nend\nbar" }
      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 2, 4 => 5, 5 => 5 } }
    end

    context 'with an embedded engine rendered by Tilt inside a tag' do
      let(:slim) { <<-SLIM }
        head
          scss class=foo:
            p { color: \#{$red}; }
            a { color: $blue; }
        = bar
      SLIM

      its(:source) { should == "_slim_lint_puts_0\n_slim_lint_puts_1\nfoo\n_slim_lint_puts_2\nbar" }
      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 2, 4 => 2, 5 => 5 } }
    end

    context 'with an embedded engine rendered by Tilt with interpolated code' do
      let(:slim) { <<-SLIM }
        markdown:
          # Hello

          Welcome \#{name}
        = bar
      SLIM

      its(:source) { should end_with "\nname\nbar" }
      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 4, 6 => 5 } }
    end

    context 'with an embedded engine rendered by Tilt with interpolated code only' do
      let(:slim) { <<-SLIM }
        - names.each do |name|
          markdown:
            \#{name.upcase}
      SLIM

      its(:source) { should =~ /\Anames.each do \|name\|\n_slim_lint_puts.*\nname.upcase\nend\z/m }
    end

    context 'with an omitted keyword value before another block' do
      let(:slim) { <<-SLIM }
        = simple_form_for(@object) do |f|
          = render 'fields', f:

          - content_for :something do
            | Some content
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        simple_form_for(@object) do |f|
        render 'fields', f:;
        content_for :something do
        _slim_lint_puts_0
        end
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 4, 4 => 5, 5 => 6, 6 => 6 } }
    end

    context 'with an omitted keyword value in multiline control code' do
      let(:slim) { <<-SLIM }
        - result = helper first,
                          second:
        - content_for :something do
          = result
      SLIM

      its(:source) { should == normalize_indent(<<-RUBY).chomp }
        result = helper first,
        second:;
        content_for :something do
        result
        end
      RUBY

      its(:source_map) { should == { 1 => 1, 2 => 2, 3 => 3, 4 => 4, 5 => 5 } }
    end
  end
end
