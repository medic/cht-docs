#!/bin/bash

# This script is used in Github Actions to do link checking on commits to branches and main, so
# please edit with care!  See ../workflows/ci.yml for specific usage.
#
# If you're doing local development and want to run link checkers locally, please use this script!
# You'll need:
# - cd to: ./.github/scripts/
# - run script: ./muffet.sh
#
# If we have errors from this script being too aggressive (see how large downloads on
# download.docker.com are excluded below) you can add additional sites as needed. Please
# use extremely granular URLs so as not to exclude more than we need to.

# Links that fail are checked again after each of these delays (in seconds), because most failures
# are just sites being briefly unavailable. Only the failed links are requested again, so that we're
# nice to sites that may flag us for excessive requests. To skip the retries when running locally,
# use: RETRY_DELAYS="" ./muffet.sh
read -ra retry_delays <<< "${RETRY_DELAYS-10 60 300}"

# when upgrading muffet, upload new binary here and rename so version is explicit in filename
run_muffet() {
  ./2.11.5.muffet "$@" \
  --buffer-size 50000 \
  --timeout 255 \
  --rate-limit 3 \
  --max-connections-per-host 6 \
  --ignore-fragments \
  --header="User-Agent: Muffet (github.com/raviqqe/muffet) on behalf of CHT Docs (docs.communityhealthtoolkit.org)" \
  --exclude "http[s]*://.*africastalking.com.*" \
  --exclude "http[s]*://github.com/medic/.*/issues/new.*" \
  --exclude "http[s]*://github.com/medic/.*/commit.*" \
  --exclude "http[s]*://github.com/medic/cht-docs/edit/main.*" \
  --exclude "http[s]*://github.com/medic/medic-infrastructure.*" \
  --exclude "http[s]*://github.com/moh-kenya/config-echis-2.0.*" \
  --exclude "http[s]*://github.com/medic/cht-android/blob/master/.github/workflows/publish.yml" \
  --exclude "http[s]*://github.com/medic/cht-core/blob/master/scripts/deploy/README.md" \
  --exclude "http[s]*://github.com/medic/cht-core/tree/master/scripts/deploy" \
  --exclude "http[s]*://github.com/palladiumkenya/openmrs-module-afyastat" \
  --exclude "http[s]*://github.com/signup" \
  --exclude "http[s]*://.*google.com/.*12345ABCDEF.*" \
  --exclude "http[s]*://.*google.com/.*14AuJ7SerLuOPESBjQlJqpBtzwSAoVf5ykTT7fjyJBT0.*" \
  --exclude "http[s]*://.*google.com/.*1pPk6FAuLUPKUYnCRgruPk6Lh5IeWzu6IPD1KTFOi6YQ.*" \
  --exclude "http[s]*://.*google.com/.*1uXSqntenhxlGOeFtP7ScLcFmoid3kagPYn-EDoodP3s.*" \
  --exclude "http[s]*://.*google.com/.*0Ao9l2yegOFn7dEJRTEw1Z3RmZm0wTEo4Nk92NjVocnc.*" \
  --exclude "http[s]*://.*google.com/.*1yUenFP-5deQ0I9c-OYDTpbKYrkl3juv9djXoLLPoQ7Y.*" \
  --exclude "http[s]*://.*google.com/.*1YPXoba9gVmD7SP-X88PpJIsIVGvY86_G.*" \
  --exclude "http[s]*://tools.google.com.*" \
  --exclude "http[s]*://www.tableau.com.*" \
  --exclude "http[s]*://doi.org/10.1080/02681102.2019.1667289" \
  --exclude "http[s]*://journals.sagepub.com/doi/full/10.1177/20552076231194924" \
  --exclude "http[s]*://garticphone.com.*" \
  --exclude "http[s]*://www.hl7.org.*" \
  --exclude "http[s]*://build.fhir.org.*" \
  --exclude "http[s]*://www.apkmirror.com/apk/google-inc.*" \
  --exclude "http[s]*://www.pluralsight.com/courses/kubernetes-packaging-applications-helm.*" \
  --exclude "http[s]*://www.pluralsight.com/paths/using-kubernetes-as-a-developer.*" \
  --exclude "http[s]*://www.intellisoftkenya.com.*" \
  --exclude "http[s]*://demo.app.medicmobile.org.*" \
  --exclude "http[s]*://www.npmjs.com.*" \
  --exclude "http[s]*://npmjs.com.*" \
  --exclude "http[s]*://.*youtu.be.*" \
  --exclude "http[s]*://.*youtube.com.*" \
  --exclude "http[s]*://docs.couchdb.org.*" \
  --exclude "http[s]*://oppiamobile.readthedocs.io*." \
  --exclude "http[s]*://borgbackup.readthedocs.io.*" \
  --exclude "http[s]*://.*udemy.com.*" \
  --exclude "http[s]*://docs.dhis2.org.*" \
  --exclude "http[s]*://stackoverflow.com/questions.*" \
  --exclude "http[s]*://.*udacity.com.*" \
  --exclude "http[s]*://.*my.local-ip.co.*" \
  --exclude "http[s]*://.*local-ip.medicmobile.org.*" \
  --exclude "http[s]*://cht.domain.com.*" \
  --exclude "http[s]*://www.docker.com.*" \
  --exclude "http[s]*://blog.angular.dev/announcing-angular-v20-b5c9c06cf301" \
  --exclude "http[s]*://askubuntu.com/a/477554" \
  --exclude "http[s]*://medium.com.*" \
  --exclude "http[s]*://www.pih.org.*" \
  --exclude "http[s]*://scientyficworld.org/how-to-avoid-local-port-conflicts-in-docker/" \
  --exclude "http[s]*://www.geeksforgeeks.org/ulimit-soft-limits-and-hard-limits-in-linux/" \
  --exclude "http[s]*://news.ycombinator.com/item?id=1547647" \
  --exclude "http[s]*://pmc.ncbi.nlm.nih.gov/articles/PMC6903365/" \
  --exclude "http[s]*://ruky.me/hacking-cht-user-interface-with-javascript-to-format-content/" \
  --exclude "http[s]*://www.sonarsource.com/" \
  --exclude "http[s]*://localhost:[3000|8443|5984]+" \
  --exclude "http[s]*://localhost$" \
  --exclude "http[s]*://127.*" \
  --exclude "http[s]*://.*\.mp4" \
  --exclude "http[s]*://.*\.js"
}

# Check one link on a page again. Muffet's exit code isn't used, as it can be for another link on the
# page: links with an invalid URL are always reported, even when they don't match --include.
link_works() {
  local page=$1 link=$2 pattern
  pattern=$(sed 's/[][\.*^$+?(){}|]/\\&/g' <<< "$link") # muffet needs a regular expression
  run_muffet "$page" --one-page-only --verbose --include "^$pattern\$" 2> /dev/null |
    grep $'^\t2[0-9][0-9]\t' | cut -f3 | grep -qxF -- "$link"
}

output=$(run_muffet http://localhost:1313) && exit 0

# muffet prints each page, followed by an indented "error<tab>link" line for each of its failed links
failures=()
while IFS= read -r line; do
  case $line in
    $'\t'*) failures+=("$page$line") ;;
    *) page=$line ;;
  esac
done <<< "$output"

# muffet failed without reporting any links, e.g. because the site isn't running
[[ ${#failures[@]} -gt 0 ]] || exit 1

for delay in "${retry_delays[@]}"; do
  echo "${#failures[@]} failed link(s), checking again in $delay seconds" >&2
  sleep "$delay"

  still_failing=()
  declare -A works=() # a link can be on many pages, but only needs to be checked once
  for failure in "${failures[@]}"; do
    IFS=$'\t' read -r page _ link <<< "$failure"
    if [[ -z ${works[$link]} ]]; then
      link_works "$page" "$link" && works[$link]=yes || works[$link]=no
    fi
    [[ ${works[$link]} == yes ]] || still_failing+=("$failure")
  done

  failures=("${still_failing[@]}")
  [[ ${#failures[@]} -gt 0 ]] || exit 0
done

# print what's left in the same format as muffet
last_page=
for failure in "${failures[@]}"; do
  IFS=$'\t' read -r page error link <<< "$failure"
  [[ $page == "$last_page" ]] || echo "$page"
  printf '\t%s\t%s\n' "$error" "$link"
  last_page=$page
done
exit 1
