package com.rtd.gtfs.validation;

import java.util.ArrayList;
import java.util.List;

/**
 * Contains validation results with errors, warnings, and info messages
 */
public class ValidationResults {
    private final List<String> errors;
    private final List<String> warnings;
    private final List<String> info;

    public ValidationResults() {
        this.errors = new ArrayList<>();
        this.warnings = new ArrayList<>();
        this.info = new ArrayList<>();
    }

    public void addError(String error) {
        errors.add(error);
    }

    public void addWarning(String warning) {
        warnings.add(warning);
    }

    public void addInfo(String info) {
        this.info.add(info);
    }

    public void reset() {
        errors.clear();
        warnings.clear();
        info.clear();
    }

    public boolean hasErrors() {
        return !errors.isEmpty();
    }

    public boolean hasWarnings() {
        return !warnings.isEmpty();
    }

    public int getErrorCount() {
        return errors.size();
    }

    public int getWarningCount() {
        return warnings.size();
    }

    public int getInfoCount() {
        return info.size();
    }

    public List<String> getErrors() {
        return new ArrayList<>(errors);
    }

    public List<String> getWarnings() {
        return new ArrayList<>(warnings);
    }

    public List<String> getInfo() {
        return new ArrayList<>(info);
    }

    public boolean isValid() {
        return errors.isEmpty();
    }

    @Override
    public String toString() {
        StringBuilder sb = new StringBuilder();

        if (!errors.isEmpty()) {
            sb.append("ERRORS:\n");
            for (String error : errors) {
                sb.append("  ❌ ").append(error).append("\n");
            }
        }

        if (!warnings.isEmpty()) {
            sb.append("WARNINGS:\n");
            for (String warning : warnings) {
                sb.append("  ⚠️ ").append(warning).append("\n");
            }
        }

        if (!info.isEmpty()) {
            sb.append("INFO:\n");
            for (String infoMsg : info) {
                sb.append("  ℹ️ ").append(infoMsg).append("\n");
            }
        }

        return sb.toString();
    }
}
