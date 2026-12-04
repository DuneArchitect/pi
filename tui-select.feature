Feature: Copy selected text without introducing line breaks at visual wraps
  In fullscreen mode, text is wrapped to fit the terminal width before selection is copied.
  A visual wrap must not change the logical text or its original line breaks.

  Background:
    Given the fullscreen TUI is active
    And automatic copy-on-select is enabled

  Scenario: Copy a long command wrapped across multiple rendered rows
    Given the transcript contains this single logical line:
      """text
      npm run test -- --project coding-agent --watch=false
      """
    And the terminal is narrow enough to render that line across multiple rows
    When I select the full line across its rendered rows and release the mouse
    Then the clipboard contains exactly "npm run test -- --project coding-agent --watch=false"
    And the clipboard contains no line break introduced by wrapping

  Scenario: Preserve spaces at soft-wrap boundaries
    Given the transcript contains this single logical line:
      """text
      alpha beta gamma delta epsilon
      """
    And the terminal is narrow enough to wrap the line between words
    When I select the full line across its rendered rows and release the mouse
    Then the clipboard contains exactly "alpha beta gamma delta epsilon"
    And spaces between words are preserved

  Scenario: Do not add line breaks when a long token wraps within a word
    Given the transcript contains this single logical line:
      """text
      abcdefghijklmnopqrstuvwxyz0123456789
      """
    And the terminal is narrow enough to wrap the token across multiple rows
    When I select the full line across its rendered rows and release the mouse
    Then the clipboard contains exactly "abcdefghijklmnopqrstuvwxyz0123456789"
    And the clipboard contains no line break introduced by wrapping

  Scenario: Preserve an actual source line break
    Given the transcript contains these two logical lines:
      """text
      first line
      second line
      """
    When I select both lines and release the mouse
    Then the clipboard contains the two lines separated by one line break
    And the clipboard contains no additional line breaks

  Scenario: Distinguish soft wraps from source line breaks in a mixed selection
    Given the transcript contains these two logical lines:
      """text
      alpha beta gamma delta
      next command with several arguments
      """
    And the terminal is narrow enough to wrap each logical line across multiple rows
    When I select from the start of the first line through the end of the second line
    And I release the mouse
    Then the clipboard contains exactly "alpha beta gamma delta\nnext command with several arguments"
    And the only line break in the clipboard corresponds to the source line break

  Scenario: Copy only the selected range across a soft wrap
    Given the transcript contains this single logical line:
      """text
      prefix selected words suffix
      """
    And the terminal wraps the line between "selected" and "words"
    When I select from "selected" through "words" across the rendered rows
    And I release the mouse
    Then the clipboard contains exactly "selected words"
    And the clipboard contains no line break introduced by wrapping
