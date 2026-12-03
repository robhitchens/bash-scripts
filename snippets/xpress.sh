#!/usr/bin/env bash
#
# maintaining leading whitespace back and forth may be difficult, unless I encode it somehow or store it off somewhere
# token format could be the following [line: |number| leadingWhitespace: |literalWhitespace| class: |class|] {content}
# if an attribute is on a separate line could include [parentToken: |class|] {content}
# if a comment spans multiple lines, will have to figure out a system for representing that as a stream of tokens.

function main {
	if [[ -t 0 ]]; then
		:
	else
		# TODO crude tokenization logic
		local lineNumber=1
		while IFS=$'\n' read -r line; do
			# for better tokenization will need to use a nested loop and traverse individual characters
			local matchFound=0
			if [[ "$line" =~ \<\/(.*)\> ]]; then
				printf 'line: %d element terminator found: %s\n' "$lineNumber" "${BASH_REMATCH[1]}"
				matchFound=1
			fi
			if [[ "$line" =~ \<[!][-]{2}(.+) ]]; then
				printf 'line: %d comment start      found: %s\n' "$lineNumber" "${BASH_REMATCH[1]}"
				matchFound=1
			fi
			if [[ "$line" =~ (.*)[-]{2}\>$ ]]; then
				printf 'line: %d comment terminator found: %s\n' "$lineNumber" "${BASH_REMATCH[1]}"
				matchFound=1
			fi
			#if [[ "$line" =~ \<([[:alpha:]]+|[[:digit:]]+|_+|-+|:+)\  ]]; then
			if [[ "$line" =~ \<(([A-Za-z0-9]|[:]|[-]|[_])+)[[:space:]](.+)/\>$ ]]; then
				printf 'line: %d element start      found: %s\n' "$lineNumber" "${BASH_REMATCH[1]}"
				printf 'line: %d element attributes      : %s\n' "$lineNumber" "${BASH_REMATCH[3]}"
				matchFound=1
			fi
			if [[ -z matchFound ]]; then
				printf 'line: %d line read               : %s\n' "$lineNumber" "$line"
			fi
			((lineNumber++))
		done
	fi
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
	main "$@"
fi
