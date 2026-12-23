type matsize = i32;
struct Matrix<T> { a: T[], m: matsize, n: matsize } // "unknown type: T"

fn read_matrix<T, F>(input: const u8[:]) -> Matrix<T> {
    let lines = input.trim();
    var a: T[>..]  = [];
    var m: matsize = 0;
    var n: matsize = 0;
    lines.each_split('\n') {
        for c in it.trim() {
            a.push(F(c));
        }
        m += 1;
        n = it.len as matsize;
    }
    Matrix<T> { a, m, n }
}

fn get(mat: const Matrix<T>&, i: matsize, j: matsize) -> T {
    mat.a[mat.m * i + j]
}

fn set(mat: Matrix<T>&, i: matsize, j: matsize, x: T) {
    mat.a[mat.m * i + j] = x;
}

// Defining the following results in "src/matrix.goose:2: error: unknown type: T"
// struct IJ { i: matsize, j: matsize }
//
// fn get(mat: const Matrix<T>&, ij: IJ) -> T {
//     mat.get(ij.i, ij.j)
// }
//
// fn set(mat: Matrix<T>&, ij: IJ, x: T) {
//     mat.set(ij.i, ij.j, x)
// }

// Or even just the following
// fn get0(mat: const Matrix<T>&) -> T {
//     mat.get(0, 0)
// }
