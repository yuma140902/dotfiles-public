if exists('b:current_syntax')
  finish
endif

syntax match ssmovscriptVisual /^V:.*/
syntax match ssmovscriptExpression /^F:.*/
syntax match ssmovscriptReference /^R:.*/
syntax match ssmovscriptComment /^#.*/
highlight default link ssmovscriptVisual String
highlight default link ssmovscriptExpression Type
highlight default link ssmovscriptReference Function
highlight default link ssmovscriptComment Comment

let b:current_syntax = 'ssmovscript'
