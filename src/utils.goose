type matsize = i16;
struct Matrix<T> { const a: T[], const m: matsize, const n: matsize }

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
    return Matrix<T> { a, m, n }
}

fn get(mat: const Matrix<T>&, i: const matsize, j: const matsize) -> T {
    return mat.a[mat.m * i + j];
}

fn to_string(x) -> u8[] {
    var y = [];
    y.format(x);
    return y;
}

// https://aardappel.github.io/goose/docs/reference.html#function-values
fn each_step<F>(lo: i64, hi: i64, step: i64 = 1) {
    var i = lo;
    while i < hi { F(i); i += step; }
}
