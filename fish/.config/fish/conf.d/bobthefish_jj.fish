# jj segment for bobthefish, falls back to the stock git segment outside jj repos
# NOTE:(@dqnk) kept out of functions/fish_prompt.fish so fisher updates don't clobber it
# set `theme_display_jj no` to always use the git segment

status is-interactive; or exit

# wrap on the first prompt, bobthefish isn't reliably loadable yet during startup
function __bobthefish_jj_setup --on-event fish_prompt
    functions -e __bobthefish_jj_setup

    functions -q fish_prompt; or return
    functions -q __bobthefish_prompt_git; or return
    functions -q __bobthefish_prompt_git_orig; and return

    for f in __bobthefish_git_project_dir __bobthefish_prompt_git
        functions -c $f {$f}_orig
        functions -e $f
        functions -c __bobthefish_jj_{$f} $f
    end
end

function __bobthefish_jj___bobthefish_git_project_dir -S -a real_pwd -d 'Print the current jj or git project base directory'
    # jj is checked here since PATH may be extended by later conf.d files
    if [ "$theme_display_jj" != no ]; and command -q jj
        set -q theme_vcs_ignore_paths
        and [ (__bobthefish_ignore_vcs_dir $real_pwd) ]
        and return

        # walk up in-process instead of spawning `jj root` on every prompt
        # a nearer .git (e.g. a submodule) wins over an outer jj repo
        set -l dir $real_pwd
        while true
            if [ -d "$dir/.jj" ]
                echo $dir
                return
            end
            [ -e "$dir/.git" ]; and break
            [ "$dir" = / ]; and break
            set dir (path dirname -- $dir)
        end
    end

    __bobthefish_git_project_dir_orig $real_pwd
end

function __bobthefish_jj___bobthefish_prompt_git -S -a git_root_dir -a real_pwd -d 'Display the actual jj or git state'
    if [ "$theme_display_jj" != no -a -d "$git_root_dir/.jj" ]; and command -q jj
        __bobthefish_prompt_jj $git_root_dir $real_pwd
    else
        __bobthefish_prompt_git_orig $git_root_dir $real_pwd
    end
end

function __bobthefish_prompt_jj -S -a jj_root_dir -a real_pwd -d 'Display the actual jj state'
    # single call for @ and the nearest bookmarks at or below it, snapshots the working copy so the dirty flag is current
    set -l out (command jj log --no-graph --color never -r '@ | heads(::@ & bookmarks())' \
        -T 'if(current_working_copy, "w " ++ change_id.shortest(8).prefix() ++ " " ++ change_id.shortest(8).rest() ++ " " ++ if(conflict, "c") ++ if(!empty, "d") ++ "\n") ++ if(local_bookmarks, "b " ++ local_bookmarks.map(|b| b.name()).join(" ") ++ "\n")' 2>/dev/null)
    or return

    set -l info (string split ' ' -- (string replace -rf '^w ' '' -- $out))
    [ -n "$info[1]" ]
    or return
    set -l bookmarks (string join ' ' -- (string replace -rf '^b ' '' -- $out))

    set -l dirty ''
    string match -q '*d*' -- $info[3]
    and set dirty "$git_dirty_glyph"

    set -l conflict ''
    string match -q '*c*' -- $info[3]
    and set conflict '!'

    set -l flags "$conflict$dirty"
    [ -n "$flags" ]
    and set flags " $flags"

    set -l flag_colors $color_repo
    if [ -n "$conflict$dirty" ]
        set flag_colors $color_repo_dirty
    end

    __bobthefish_path_segment $jj_root_dir project

    __bobthefish_start_segment $flag_colors
    echo -ns $branch_glyph ' '
    [ "$bookmarks" ]
    and echo -ns $bookmarks ' '

    # unique change id prefix in bold, like jj log
    set_color --bold
    echo -ns $info[1]
    set_color normal
    set_color -b $flag_colors
    echo -ns $info[2] $flags ' '
    set_color normal

    set -l project_pwd (__bobthefish_project_pwd $jj_root_dir $real_pwd)
    if [ "$project_pwd" ]
        if [ -w "$real_pwd" ]
            __bobthefish_start_segment $color_path
        else
            __bobthefish_start_segment $color_path_nowrite
        end

        echo -ns $project_pwd ' '
    end
end
