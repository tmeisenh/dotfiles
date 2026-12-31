#!/usr/bin/env bash
# updates system ctags file
#
# Used with ../.ctags, plus:
#   darwin.zsh:      alias ctags-objc="ctags --languages=objectivec --langmap=objectivec:.h.m"
#   myfiletypes.vim: autocmd BufNewFile,BufRead *.h,*.m set tags+=~/git/global-objc-tags

cd /System/Library/Frameworks || exit

sdks=(
  CoreData.framework
  Security.framework
)

for f in "${sdks[@]}"; do
  (
    cd "$f" || exit
    ctags --languages=objectivec --langmap=objectivec:.h.m --append -f ~/git/global-objc-tags
  )
done

## uikit is elsewhere...
# xcode_path=$(xcode-select -p) # Unused variable
cd /Applications/Xcode.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS.sdk/System/Library/Frameworks/UIKit.framework || exit
ctags --languages=objectivec --langmap=objectivec:.h.m --append -f ~/git/global-objc-tags
