# frozen_string_literal: true

module CourseNavigation
  class Generator < Jekyll::Generator
    priority :low

    def generate(site)
      courses = {}
      Array(site.data['courses']).each do |settings|
        course = courses[settings.fetch('title')] = node(settings.fetch('title'))
        %w[level source_url].each { |key| course[key] = settings[key] }
        Array(settings['outline']).each { |path| find_path(course, path) }
        Array(settings['lessons']).each do |lesson|
          course['children'] << node(lesson.fetch('title')).merge(
            'video_id' => lesson.fetch('id'),
            'source_url' => "https://www.youtube.com/watch?v=#{lesson.fetch('id')}"
          )
        end
      end

      site.posts.docs.sort_by { |post| [post.date, post.data['series_index'].to_i, post.path] }.each do |post|
        title = Array(post.data['categories']).first
        next unless title

        course = courses[title] ||= node(title)
        add_post(course, post)
      end

      site.data['course_navigation'] = courses.values
      site.data['course_navigation_by_title'] = courses
    end

    private

    def node(title)
      { 'title' => title, 'children' => [] }
    end

    def find_path(parent, parts)
      parts.reduce(parent) do |current, title|
        title = String(title).strip
        next current if title.empty?

        child = current['children'].find { |item| item['title'] == title }
        next child if child

        node(title).tap { |item| current['children'] << item }
      end
    end

    def add_post(course, post)
      video_id = post.data['source_video_id']
      if video_id
        entry = course['children'].find { |item| item['video_id'] == video_id }
        entry ||= node(post.data['course_unit'] || post.data.fetch('title')).tap do |item|
          course['children'] << item
        end
        entry['video_id'] = video_id
        entry['source_url'] ||= post.data['source_video_url']
      else
        path = Array(post.data['course_path'])
        path = [post.data.fetch('title')] if path.empty?
        entry = find_path(course, path)
        entry = find_path(entry, [post.data.fetch('title')]) if entry['url']
      end

      entry['url'] = post.url
      add_sections(entry, post.url, post.data['course_sections'])
    end

    def add_sections(entry, post_url, sections)
      Array(sections).each do |section|
        child = find_path(entry, [section.fetch('title')])
        anchor = section['anchor']
        child['url'] = "#{post_url}##{anchor}" if anchor
        add_sections(child, post_url, section['children'])
      end
    end
  end
end
