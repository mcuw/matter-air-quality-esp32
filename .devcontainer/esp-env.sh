# Sourced by interactive shells: makes idf.py and the esp-matter tools available.
if [ -z "${ESP_ENV_LOADED:-}" ]; then
  export IDF_PATH_FORCE=1
  . "$IDF_PATH/export.sh" > /dev/null 2>&1
  . "$ESP_MATTER_PATH/export.sh" > /dev/null 2>&1
  export ESP_ENV_LOADED=1
fi
