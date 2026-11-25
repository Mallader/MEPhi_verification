/^[[:space:]]*(#[[:space:]]*)?UVM_(ERROR|FATAL)[[:space:]]*:[[:space:]]*[0-9]+[[:space:]]*$/ {
    severity = $0 ~ /UVM_ERROR/ ? "error" : "fatal"
    summaries[FILENAME, severity]++
    sub(/^[^:]*:/, "")
    failures[FILENAME] += $0 + 0
}

/^[[:space:]]*(#[[:space:]]*)?UVM_INFO .*\[TEST_DONE\]/ {
    completed[FILENAME] = 1
}

END {
    for (i = 1; i < ARGC; i++) {
        path = ARGV[i]
        if (summaries[path, "error"] != 1 || summaries[path, "fatal"] != 1) {
            print "Incomplete UVM run. See " path
        } else if (failures[path]) {
            print "UVM test failed. See " path
        } else if (!completed[path]) {
            print "Missing end of run. See " path
        } else {
            continue
        }
        status = 1
    }
    if (status) {
        exit status
    }
}
