# frozen_string_literal: true

module CourseNavigation
  class Generator < Jekyll::Generator
    priority :low

    def generate(site)
      groups = Array(site.data['category_groups']).to_h { |title| [title, node(title)] }
      %w[초급 중급 고급].each { |level| find_path(groups.fetch('C++'), [level]) }
      courses = {}
      numbered_courses = []
      Array(site.data['courses']).each do |settings|
        group_title, *path = settings.fetch('navigation')
        course = courses[settings.fetch('title')] = find_path(groups.fetch(group_title), path)
        course['hide_from_navigation'] = true if settings['hide_from_navigation']
        numbered_courses << course if settings['numbered_outline']
        Array(settings['outline']).each { |path| find_path(course, path) }
        Array(settings['lessons']).each do |lesson|
          course['children'] << node(lesson.fetch('title')).merge(
            'video_id' => lesson.fetch('id'),
            'source_url' => "https://www.youtube.com/watch?v=#{lesson.fetch('id')}"
          )
        end
      end

      site.posts.docs.sort_by { |post| [post.date, post.data['series_index'].to_i, post.path] }.each do |post|
        group_title = Array(post.data['categories']).first
        next unless group_title

        group = groups[group_title] ||= node(group_title)
        title = post.data['course_title']
        course = title ? (courses[title] ||= find_path(group, [title])) : group
        add_post(course, post)
      end

      numbered_courses.each do |course|
        course['children'].each_with_index do |entry, index|
          title = entry['title'].sub(/\A(?:Chapter \d+:|\d+(?:\.\d+)*\.?)\s+/, '')
          entry['display_title'] = "#{index + 1}. #{title}"
        end
      end

      add_post_navigation(courses, site.posts.docs)
      groups.each_value { |group| hide_course_entries(group) }
      site.data['course_navigation'] = groups.values
      site.data['course_navigation_by_title'] = groups
    end

    private

    def node(title)
      { 'title' => title, 'children' => [] }
    end

    def hide_course_entries(node)
      node['children'].reject! { |child| child['hide_from_navigation'] }
      node['children'].each { |child| hide_course_entries(child) }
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
    end

    def add_post_navigation(courses, posts)
      posts_by_url = posts.to_h { |post| [post.url, post.data] }
      courses.each_value do |course|
        post_urls(course['children']).each_cons(2) do |previous_url, next_url|
          previous = posts_by_url.fetch(previous_url)
          following = posts_by_url.fetch(next_url)
          previous['course_next_post'] = { 'url' => next_url, 'title' => following.fetch('title') }
          following['course_previous_post'] = { 'url' => previous_url, 'title' => previous.fetch('title') }
        end
      end
    end

    def post_urls(entries)
      entries.flat_map { |entry| [entry['url'], *post_urls(entry['children'])].compact }
    end
  end
end
