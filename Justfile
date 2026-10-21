import '~/dotfiles/just/podcasts/justfile'
import '~/dotfiles/just/uv/justfile'
import '~/dotfiles/just/django/justfile'

default_pattern := "extract_wisdom"

yt video pattern=default_pattern:
	fabric -y "{{video}}" --stream --pattern {{pattern}}


t3add project_title:
	t3 project add --title {{project_title}} .
