require "rouge"

module Audits1984
  module ApplicationHelper
    include Audits1984::Engine.routes.url_helpers
    def auditor_name_for(auditor)
      if auditor == Audits1984::Current.auditor
        "You"
      else
        auditor.public_send(Audits1984.auditor_name_attribute)
      end
    end

    def format_date(date)
      # <time datetime="2016-1-1">11:09 PM - 1 Jan 2016</time>
      date.strftime("%Y-%m-%d")
    end

    def format_date_and_time(date)
      # <time datetime="2016-1-1">11:09 PM - 1 Jan 2016</time>
      date.strftime("%Y-%m-%d at %I:%M %P")
    end

    def relative_time_in_words(time, options = {})
      distance = distance_of_time_in_words(Time.current, time, options)
      if time > Time.current
        "in #{distance}"
      else
        "#{distance} ago"
      end
    end

    def command_heading(session)
      case session.reason
      when /\Arails runner(?: \(via .+?\))?(?:: |\z)/ then "Rails runner"
      when /\Arails query(?: \(via .+?\))?(?:: |\z)/ then "Rails query"
      else "Protected access"
      end
    end

    def highlighted_code_from(commands)
      highlight_code commands.collect(&:statements).collect(&:strip).filter(&:present?).join("\n")
    end

    def highlight_code(source)
      formatter = Rouge::Formatters::HTMLLinewise.new(Rouge::Formatters::HTML.new)
      lexer = Rouge::Lexers::Ruby.new
      formatter.format(lexer.lex(source)).html_safe
    end

    # Text a console user typed, such as a session's reason or a sensitive access's
    # justification, shown as text with its URLs linked.
    def text_with_links(text)
      Rinku.auto_link(h(text.to_s)).html_safe
    end

    def sensitive_session_decoration(session)
      "*" if session.sensitive?
    end
  end
end
