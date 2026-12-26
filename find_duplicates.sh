#!/bin/zsh

# Set Zsh options
setopt extendedglob nullglob

echo "🔎 Searching recursively (in all subdirectories) for files x.y and x-1.y with the same size..."
echo "--------------------------------------------------------"

# Use the 'find' utility for robust, shell-independent recursion
# The -print0 and read -d '' are used for safely handling filenames with spaces or special characters.
find . -type f -name '*.*' -print0 | while IFS= read -r -d $'\0' file_xy ; do

    # Strip the leading './' from the file name if it exists (for cleaner matching)
    file_xy="${file_xy#./}"

    # 1. Use Zsh's pattern matching to split the filename into base (x) and extension (y)
    # This regex is optimized to find the LAST dot for the extension
    if [[ $file_xy =~ '(.*)\.(.*)' ]]; then
        # $match[1] contains the full path and base name (e.g., 2025-11-01/2025-11-01_14-09-45)
        base_x_full="$match[1]" 
        # $match[2] contains the extension (e.g., jpg)
        ext_y="$match[2]"       

        # 2. Skip files whose base name already ends with '-1'
        # We only process the 'x.y' file to look for 'x-1.y'.
        if [[ $base_x_full =~ '.*-1$' ]]; then
            continue 
        fi
        
        # 3. Construct the name of the corresponding 'x-1.y' file
        file_x_minus_1="${base_x_full}-1.${ext_y}"

        # 4. Check if the 'x-1.y' file exists and is a regular file
        if [[ -f "$file_x_minus_1" ]]; then
            
            # 5. Get the sizes of both files in bytes using macOS/BSD stat syntax
            # -f "%z" gets the size of the file in bytes.
            size_xy=$(stat -f "%z" "$file_xy" 2>/dev/null)
            size_x_minus_1=$(stat -f "%z" "$file_x_minus_1" 2>/dev/null)

            # 6. Compare the sizes
            if [[ "$size_xy" -eq "$size_x_minus_1" ]]; then
                
                # Format the size for readability. Note: 'numfmt' is not standard on macOS.
                # We will use the size in bytes directly, or simple division for MB/KB.
                
                # Simple calculation for Mebibytes (MiB) for better display
                size_mib=$(printf "%.2f MiB" $((size_xy / 1024 / 1024)) )

                echo "✅ Match Found:"
                echo "   - **$file_xy**"
                echo "   - **$file_x_minus_1**"
                echo "   -> Size: $size_mib ($size_xy bytes)"
            fi
        fi
    fi
done

echo "--------------------------------------------------------"
echo "✅ Search complete."

# Clean up options
unsetopt extendedglob nullglob
