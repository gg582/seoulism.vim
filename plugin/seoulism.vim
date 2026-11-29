" plugin/seoulism.vim - twilight mode glue

if exists('g:loaded_seoulism') | finish | endif
let g:loaded_seoulism = 1

augroup SeoulismTwilight
  autocmd!
  " Keep statusline themes (lightline/airline/lualine) in step with the
  " colorscheme palette on every `:colorscheme seoulism`.
  autocmd ColorScheme seoulism call seoulism#twilight#SyncStatusline()
  " `colorscheme seoulism` may run in vimrc before g:seoulism_twilight is
  " set: apply the blend once startup is done.
  autocmd VimEnter * ++nested
        \ if get(g:, 'colors_name', '') ==# 'seoulism'
        \   && get(g:, 'seoulism_twilight', 0)
        \   && !exists('g:seoulism_twilight_state')
        \ |   colorscheme seoulism
        \ | endif
augroup END
