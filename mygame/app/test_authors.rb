# Checks the repository's AUTHORS.txt: full name, CSU email, then @github-user.
#
# DragonRuby has neither Minitest nor Regexp, so the formats are checked by
# hand and the tests run with DragonRuby's own test runner, which calls every
# top-level method named test_* with (args, assert). From the top of the
# repository (use the binary for your platform):
#
#   ./dragonruby.macos mygame --test app/test_authors.rb --no-tick
#
# When a check fails, its message says which line is wrong, what was found,
# why it was rejected and what the line should look like.
#
# DragonRuby works on bytes, so any character outside of ASCII (é, ñ, ’ ...)
# counts as a letter in a name.

# Checks and failure messages for AUTHORS.txt.
module Authors
  # Character tests and phrasing helpers shared by the checks.
  module Text
    def ascii_letter?(char)
      ("a".."z").cover?(char.downcase)
    end

    def digit?(char)
      ("0".."9").cover?(char)
    end

    def letter?(char)
      ascii_letter?(char) || char.ord >= 128
    end

    def alphanumeric?(char)
      ascii_letter?(char) || digit?(char)
    end

    # The distinct characters of text that the block rejects.
    def invalid_chars(text, &valid)
      text.chars.reject(&valid).uniq
    end

    def describe_chars(chars)
      sentence(chars.map { |c| describe_char(c) }.uniq)
    end

    # Names a character so that invisible and non-ASCII ones are readable.
    def describe_char(char)
      return "a space" if char == " "
      return "a tab" if char == "\t"
      return "a non-ASCII character (such as an accented letter or a curly quote)" if char.ord >= 128

      "\"#{char}\""
    end

    def quote_all(words)
      sentence(words.map { |word| "\"#{word}\"" })
    end

    # ["a", "b", "c"] => "a, b and c"
    def sentence(items)
      return items.join if items.size < 2

      "#{items[0...-1].join(", ")} and #{items[-1]}"
    end
  end

  # Formats accepted in AUTHORS.txt. Each *_problems method returns the reasons
  # a line is invalid, each one a short phrase such as "it is blank". An empty
  # list means the line is valid.
  module Format
    extend Text

    PATH = File.join(DR.get_base_dir, "AUTHORS.txt")
    README_EXAMPLE = ["Tuffy Titan", "tuffy@csu.fullerton.edu", "@tuffytitan"].freeze
    LABELS = ["your full name", "your CSU email address", "your GitHub user name prefixed with @"].freeze

    NAME_PUNCTUATION = [".", "'", "-"].freeze
    CSU_DOMAIN = "csu.fullerton.edu".freeze
    EMAIL_SYMBOLS = [".", "_", "%", "+", "-"].freeze
    GITHUB_USER_MAX = 39

    # The file's lines with surrounding whitespace and trailing blank lines removed.
    def self.lines
      return [] unless File.exist?(PATH)

      # File.read returns nil in DragonRuby, so read line by line.
      lines = []
      File.foreach(PATH) { |line| lines << line.strip }
      lines.pop while lines.last == ""
      lines
    end

    # Two or more words separated by spaces. Each word starts with a letter and
    # may also hold periods (initials), apostrophes and hyphens, so middle names,
    # hyphenated surnames and multi-word surnames are all accepted.
    def self.name_problems(text)
      return ["it is blank"] if text.empty?
      return ["it looks like an email address or GitHub user name, not a name"] if text.include?("@")

      problems = []
      problems << "it has spaces before or after it" unless text == text.strip
      problems + name_word_problems(text.split) + name_char_problems(text)
    end

    def self.name_word_problems(words)
      problems = []
      problems << "it needs at least a first and a last name" if words.size < 2
      odd = words.reject { |word| letter?(word[0]) }
      problems << "#{quote_all(odd)} must start with a letter" unless odd.empty?
      problems
    end

    def self.name_char_problems(text)
      bad = invalid_chars(text) { |c| c == " " || letter?(c) || NAME_PUNCTUATION.include?(c) }
      return [] if bad.empty?

      ["it contains #{describe_chars(bad)}; a name may only use letters, spaces, periods, apostrophes and hyphens"]
    end

    # A user name of letters, digits and ._%+- at csu.fullerton.edu, in any case.
    def self.email_problems(text)
      return ["it is blank"] if text.empty?
      return ["it has no @; write it as yourname@#{CSU_DOMAIN}"] unless text.include?("@")
      return ["it has #{text.count("@")} @ signs; an email address has exactly one"] if text.count("@") > 1
      return ["it looks like a GitHub user name; line 2 is your CSU email address"] if github_like?(text)

      at = text.index("@")
      email_user_problems(text[0...at]) + email_domain_problems(text[(at + 1)..])
    end

    def self.github_like?(text)
      text.start_with?("@") && !text.include?(".")
    end

    def self.email_user_problems(user)
      return ["nothing comes before the @"] if user.empty?

      bad = invalid_chars(user) { |c| alphanumeric?(c) || EMAIL_SYMBOLS.include?(c) }
      return [] if bad.empty?

      ["the part before the @ contains #{describe_chars(bad)}; use only letters, digits and . _ % + -"]
    end

    def self.email_domain_problems(domain)
      return [] if domain.downcase == CSU_DOMAIN
      return ["nothing comes after the @; it should end in @#{CSU_DOMAIN}"] if domain.empty?

      ["it ends in @#{domain} instead of @#{CSU_DOMAIN}; use your CSU email address"]
    end

    # @ then 1 to 39 letters, digits or hyphens, which is what GitHub allows.
    def self.github_user_problems(text)
      return ["it is blank"] if text.empty?

      has_at = text.start_with?("@")
      if !has_at && text.include?("@")
        return ["it looks like an email address; line 3 is your GitHub user name, such as @tuffytitan"]
      end

      problems = github_name_problems(has_at ? text[1..] : text)
      return problems if has_at
      return ["it doesn't start with @; write it as @#{text}"] if problems.empty?

      ["it doesn't start with @"] + problems
    end

    def self.github_name_problems(user)
      return ["nothing comes after the @"] if user.empty?

      problems = []
      if user.length > GITHUB_USER_MAX
        problems << "the user name is #{user.length} characters long; GitHub allows at most #{GITHUB_USER_MAX}"
      end
      bad = invalid_chars(user) { |c| alphanumeric?(c) || c == "-" }
      unless bad.empty?
        problems << "it contains #{describe_chars(bad)}; GitHub user names use only letters, digits and hyphens"
      end
      problems + hyphen_problems(user)
    end

    # Hyphens may only appear one at a time between letters or digits.
    def self.hyphen_problems(user)
      problems = []
      problems << "it starts with a hyphen" if user.start_with?("-")
      problems << "it ends with a hyphen" if user.end_with?("-")
      problems << "it has two hyphens in a row" if user.include?("--")
      problems
    end
  end

  # Failure messages for AUTHORS.txt, written for the student fixing the file.
  # Each method returns nil when there is nothing to report.
  module Report
    def self.expected
      [
        "AUTHORS.txt needs exactly three lines:",
        *Format::LABELS.each_with_index.map { |label, i| "  #{i + 1}. #{label}" },
        "For example:",
        *Format::README_EXAMPLE.map { |line| "    #{line}" }
      ].join("\n")
    end

    def self.missing_file
      return nil if File.exist?(Format::PATH)

      "AUTHORS.txt was not found at #{Format::PATH}. " \
        "Create it at the top of the repository, next to README.md.\n#{expected}"
    end

    def self.empty_file(lines)
      return missing_file unless File.exist?(Format::PATH)
      return nil unless lines.empty?

      "AUTHORS.txt is empty.\n#{expected}"
    end

    def self.wrong_line_count(lines)
      return empty_file(lines) if lines.empty?
      return nil if lines.size == 3

      hints = []
      hints << "Put the name, email address and GitHub user name on separate lines." if lines.size == 1
      hints << "Remove the blank lines." if lines.include?("")
      "AUTHORS.txt has #{count(lines.size, "line")}, but it must have exactly 3. It contains:\n" \
        "#{numbered(lines)}\n#{(hints + [expected]).join("\n")}"
    end

    # Checks line `number` (counting from 1) with the block, which returns that
    # line's problems.
    def self.line_failure(lines, number)
      label = Format::LABELS[number - 1]
      text = lines[number - 1]
      return missing_line(lines, number, label) if text.nil?

      problems = yield(text)
      return nil if problems.empty?

      "Line #{number} of AUTHORS.txt should be #{label}, but \"#{text}\" is not valid:\n" \
        "#{problems.map { |problem| "  - #{problem}" }.join("\n")}\n" \
        "Example: #{Format::README_EXAMPLE[number - 1]}"
    end

    def self.missing_line(lines, number, label)
      found = if !lines.empty? then "AUTHORS.txt has only #{count(lines.size, "line")}"
              elsif File.exist?(Format::PATH) then "AUTHORS.txt is empty"
              else "AUTHORS.txt was not found at #{Format::PATH}"
              end
      "Line #{number} of AUTHORS.txt should be #{label}, but #{found}.\n#{expected}"
    end

    def self.readme_example_left(lines)
      return nil unless lines == Format::README_EXAMPLE

      "AUTHORS.txt still contains the example from the README:\n#{numbered(lines)}\n" \
        "Replace it with your own name, CSU email address and GitHub user name."
    end

    def self.numbered(lines)
      numbered = []
      lines.each_with_index { |line, i| numbered << "  #{i + 1}: #{line.empty? ? "(blank line)" : line}" }
      numbered.join("\n")
    end

    def self.count(number, noun)
      "#{number} #{noun}#{"s" unless number == 1}"
    end
  end
end

# Passes when message is nil; otherwise fails and prints the message.
def assert_no_report(assert, message)
  assert.true! message.nil?, message
end

# Tests for AUTHORS.txt itself.

def test_authors_file_exists(_args, assert)
  assert_no_report assert, Authors::Report.missing_file
end

def test_authors_file_is_not_empty(_args, assert)
  assert_no_report assert, Authors::Report.empty_file(Authors::Format.lines)
end

def test_authors_file_has_exactly_three_lines(_args, assert)
  assert_no_report assert, Authors::Report.wrong_line_count(Authors::Format.lines)
end

def test_authors_first_line_is_a_first_and_last_name(_args, assert)
  report = Authors::Report.line_failure(Authors::Format.lines, 1) { |text| Authors::Format.name_problems(text) }
  assert_no_report assert, report
end

def test_authors_second_line_is_a_csu_email_address(_args, assert)
  report = Authors::Report.line_failure(Authors::Format.lines, 2) { |text| Authors::Format.email_problems(text) }
  assert_no_report assert, report
end

def test_authors_third_line_is_a_github_user_name_prefixed_with_at(_args, assert)
  report = Authors::Report.line_failure(Authors::Format.lines, 3) { |text| Authors::Format.github_user_problems(text) }
  assert_no_report assert, report
end

def test_authors_file_does_not_contain_the_readme_example(_args, assert)
  assert_no_report assert, Authors::Report.readme_example_left(Authors::Format.lines)
end

# Tests for the format checks, so the tests above can be trusted.

def assert_accepts(assert, text, problems)
  assert.true! problems.empty?, "#{text.inspect} should be accepted, but: #{problems.join("; ")}"
end

def assert_rejects(assert, text, problems)
  assert.false! problems.empty?, "#{text.inspect} should be rejected"
end

# Checks that the reasons given for rejecting text mention phrase.
def assert_explains(assert, text, problems, phrase)
  assert.true! problems.join("; ").include?(phrase),
               "#{text.inspect} should be explained with #{phrase.inspect}, but got: #{problems.inspect}"
end

def test_authors_format_accepts_names(_args, assert)
  ["Tuffy Titan", "Tuffy Q. Titan", "Tuffy Quincy Titan", "Tuffy Titan-Smith",
   "Tuffy de la Cruz", "Tuffy O'Brien", "Tuffy O’Brien", "José Núñez"].each do |name|
    assert_accepts assert, name, Authors::Format.name_problems(name)
  end
end

def test_authors_format_rejects_names(_args, assert)
  ["", "Tuffy", "Tuffy ", " Tuffy Titan", "Tuffy Titan2", "Tuffy_Titan", "-Tuffy Titan",
   "Tuffy\tTitan", "tuffy@csu.fullerton.edu"].each do |name|
    assert_rejects assert, name, Authors::Format.name_problems(name)
  end
end

def test_authors_format_explains_bad_names(_args, assert)
  { "" => "it is blank",
    "Tuffy" => "first and a last name",
    "Tuffy " => "spaces before or after",
    "Tuffy Titan2" => "contains \"2\"",
    "Tuffy\tTitan" => "contains a tab",
    "-Tuffy Titan" => "\"-Tuffy\" must start with a letter",
    "tuffy@csu.fullerton.edu" => "looks like an email address" }.each do |name, phrase|
    assert_explains assert, name, Authors::Format.name_problems(name), phrase
  end
end

def test_authors_format_accepts_emails(_args, assert)
  ["tuffy@csu.fullerton.edu", "tuffy.titan@csu.fullerton.edu", "t+cs386@csu.fullerton.edu",
   "Tuffy@CSU.Fullerton.edu"].each do |email|
    assert_accepts assert, email, Authors::Format.email_problems(email)
  end
end

def test_authors_format_rejects_emails(_args, assert)
  ["", "tuffy", "tuffy@fullerton.edu", "tuffy@gmail.com", "tuffy@csu.fullerton.edu.evil.com",
   "tuffy@mail.csu.fullerton.edu", "@csu.fullerton.edu", "a b@csu.fullerton.edu"].each do |email|
    assert_rejects assert, email, Authors::Format.email_problems(email)
  end
end

def test_authors_format_explains_bad_emails(_args, assert)
  { "tuffy" => "has no @",
    "tuffy@@csu.fullerton.edu" => "2 @ signs",
    "@tuffytitan" => "looks like a GitHub user name",
    "@csu.fullerton.edu" => "nothing comes before the @",
    "tuffy@" => "nothing comes after the @",
    "tuffy@gmail.com" => "ends in @gmail.com instead of @csu.fullerton.edu",
    "a b@csu.fullerton.edu" => "contains a space",
    "josé@csu.fullerton.edu" => "non-ASCII character" }.each do |email, phrase|
    assert_explains assert, email, Authors::Format.email_problems(email), phrase
  end
end

def test_authors_format_accepts_github_user_names(_args, assert)
  ["@tuffytitan", "@tuffy-titan", "@t", "@Tuffy123", "@#{"a" * 39}"].each do |user|
    assert_accepts assert, user, Authors::Format.github_user_problems(user)
  end
end

def test_authors_format_rejects_github_user_names(_args, assert)
  ["", "@", "tuffytitan", "@-tuffy", "@tuffy-", "@tuffy--titan", "@tuffy titan",
   "@tuffy_titan", "@#{"a" * 40}"].each do |user|
    assert_rejects assert, user, Authors::Format.github_user_problems(user)
  end
end

def test_authors_format_explains_bad_github_user_names(_args, assert)
  { "@" => "nothing comes after the @",
    "tuffytitan" => "write it as @tuffytitan",
    "tuffy_titan" => "doesn't start with @",
    "tuffy@csu.fullerton.edu" => "looks like an email address",
    "@-tuffy" => "starts with a hyphen",
    "@tuffy-" => "ends with a hyphen",
    "@tuffy--titan" => "two hyphens in a row",
    "@tuffy_titan" => "contains \"_\"",
    "@#{"a" * 40}" => "40 characters long" }.each do |user, phrase|
    assert_explains assert, user, Authors::Format.github_user_problems(user), phrase
  end
end

# Tests for the whole-file messages.

def test_authors_report_lists_lines_when_the_count_is_wrong(_args, assert)
  report = Authors::Report.wrong_line_count(["Tuffy Titan", "", "tuffy@csu.fullerton.edu", "@tuffytitan"]).to_s
  ["has 4 lines", "2: (blank line)", "Remove the blank lines"].each do |phrase|
    assert.true! report.include?(phrase), "Expected #{phrase.inspect} in:\n#{report}"
  end
end

def test_authors_report_explains_one_line_files(_args, assert)
  report = Authors::Report.wrong_line_count(["Tuffy Titan, tuffy@csu.fullerton.edu, @tuffytitan"]).to_s
  assert.true! report.include?("separate lines"), "Expected a hint about separate lines in:\n#{report}"
end

def test_authors_report_names_a_missing_line(_args, assert)
  report = Authors::Report.line_failure(["Tuffy Titan"], 2) { |text| Authors::Format.email_problems(text) }.to_s
  expected = "Line 2 of AUTHORS.txt should be your CSU email address, but AUTHORS.txt has only 1 line"
  assert.true! report.include?(expected), "Unexpected report:\n#{report}"
end

def test_authors_report_quotes_the_bad_line(_args, assert)
  lines = ["Tuffy Titan", "tuffy@gmail.com", "@tuffytitan"]
  report = Authors::Report.line_failure(lines, 2) { |text| Authors::Format.email_problems(text) }.to_s
  ["\"tuffy@gmail.com\" is not valid", "instead of @csu.fullerton.edu",
   "Example: tuffy@csu.fullerton.edu"].each do |phrase|
    assert.true! report.include?(phrase), "Expected #{phrase.inspect} in:\n#{report}"
  end
end

def test_authors_report_is_nil_for_a_valid_line(_args, assert)
  report = Authors::Report.line_failure(Authors::Format::README_EXAMPLE, 3) do |text|
    Authors::Format.github_user_problems(text)
  end
  assert.true! report.nil?, "Expected no report, got:\n#{report}"
end
