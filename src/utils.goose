type matsize = i32;
struct Matrix<T> { a: T[], m: matsize, n: matsize }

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

// https://aardappel.github.io/goose/docs/reference.html#function-values
fn each_step<F>(lo: i64, hi: i64, step: i64 = 1) {
    var i = lo;
    while i < hi { F(i); i += step; }
}
