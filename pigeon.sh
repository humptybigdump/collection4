
pidgeons=$1
holes=$(( $pidgeons -  1))

vars=$(($pidgeons * $holes))
cls=$(($pidgeons + $holes*($pidgeons * ($pidgeons-1)/2)))

echo "p cnf $vars $cls"

function map {
    echo $(($1*$holes + $2 + 1 - $pidgeons))
}

#every pidgeon has a hole
for p in $(seq 1 $pidgeons); do
    for h in $(seq 1 $holes); do
		echo -n $(map $p $h)" "
    done
    echo "0"
done

#every hole amo pidgeon
for h in `seq 1 $holes`; do
    for p1 in `seq 1 $((pidgeons-1))`; do
		for p2 in `seq $(($p1+1)) $pidgeons`; do
			echo "-`map $p1 $h` -`map $p2 $h` 0"
		done
    done
done
